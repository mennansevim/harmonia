# Vocalart (paket `resonia`) — mimari ölçüm ve kanıt raporu

Tarih: 2026-12-18. Kaynak: `/Users/sevimm/Documents/Projects/vocalart-astra` (dal `feat/astra-yenileme`, commit `3fb8dcd baseline`).
Yöntem: yalnız statik okuma. Uygulama derlenmedi, `flutter test` çalıştırılmadı, repoda hiçbir dosya değiştirilmedi.
Betikler `/tmp/astra-arch/` altında (`dartlex.py`, `reach.py`, `label.py`, `decls.py`, `symusers.py`, `members.py`,
`tokens.py`, `layers.py`, `deadsyms.py`; 7–9. bölümler için `sec7_count.py`, `l10n.py`, `l10n_outside.py`). Ham çıktılar:
`classes.json`, `unreach_labeled.json`, `tests_unreach.json`, `kits.json`, `tokens.json`, `layers.json`, `trainer_store_members.txt`.
`test/trainer/screenshot_tour_test.dart` istenildiği gibi incelenmedi.
Analiz sırasında (12:44-12:49) worktree'de izlenmeyen bir `test/astra/` klasörü belirdi; benim oluşturduğum bir şey değil. Test sayımları bu klasör oluşmadan önce yapıldı, klasör sayımlara dahil değil.

Ölçüm notları:
- "Satır" = dosyadaki satır sayısı (boş satır ve yorum dahil).
- İçe aktarma grafiği `import` / `export` / `part` yönergelerinden kuruldu. Koşullu import'ların (`if (dart.library…)`) iki dalı da
  erişilebilir sayıldı. Yorumlar ayıklandı. Çözülemeyen hedef: 0.
- Sembol kullanım sayıları ad eşleşmesiyle yapıldı (analyzer değil). Aynı adlı iki sınıf (`StatTile`) gibi durumlar ayrıca belirtildi.

Genel boyut: **lib 436 dosya / 136.155 satır**, test 342 dosya / 73.224 satır, tool 20 Dart dosyası, integration_test 3 dosya.

## Öne çıkan bulgular (özet)

1. **Erişilemeyen kod.** Altı girişin hiçbirinden erişilemeyen **98 dosya / 20.878 satır** var; kullanıcının sayısı doğrulandı. Dağılım:
   - 85 dosya yalnız testlerden erişiliyor.
   - 9 dosya tool/ tarafından (ve testlerden) kullanılıyor.
   - 4 dosyayı hiç kimse import etmiyor.
   
   Yalnız `main.dart` kök alınırsa sayı 131 dosya / 28.281 satıra çıkıyor. En büyük blok, eski `ResoniaApp` kabuğu (48 dosya / 12.211 satır). AKOR dosyaları (16 + QA girişinden 9) ayrıca işaretlendi; silme adayı değiller.
2. **Dev dosyalar.** `home_shell.dart` 3.626 satır ve 63 üst düzey bildirim içeriyor. İçinde "bugün planı" mantığı (`todaySteps`, 262 satır) UI ile karışık. `kit.dart` 2.448 satır ve 121 dosya tarafından import ediliyor. İkisi de barrel + export yöntemiyle import satırları değişmeden bölünebilir.
3. **TrainerStore.** 186 üye (77 alan, 41 getter, 66 metot) ve 49 public değiştirilebilir alan var; UI bu alanlara doğrudan yazıyor. Kayıt tek JSON belgesinde: `ear_trainer.json`, 52 anahtar.
   - `version` yazılıyor ama hiç okunmuyor; göç yok.
   - Okuma hoşgörülü: bir anahtar yeniden adlandırılırsa veri sessizce kaybolur.
   - 1 MB sınırı aşılınca yazma hatası yutuluyor.
4. **İki UI kiti.** Eski `resonia_ui`'yi üretimde yalnız 2 dosya kullanıyor; ikisi de canlı ritim ekranı zincirinde. O ekran Egzersizler'den açılınca eski açık temayla sarılıyor, paket dersinden açılınca sarılmıyor. Yani aynı ekran iki farklı tema altında çalışıyor (statik çıkarım).
5. **Tasarım token'ları.**
   - Üretimde 246 sayısal `fontSize` (34 farklı değer; 125 kullanım DESIGN ölçeği dışında) ve 26 farklı radius değeri var.
   - Trainer kodunda radius/spacing token'ı yok. Tek spacing/radius sabitleri eski `ResoniaSpacing`/`ResoniaRadius`; değerleri DESIGN.md ile çelişiyor.
   - Mercan Egzersizler satır ikonlarında Aralık ve Ritim için süs olarak kullanılıyor (exercise_tab_parts.dart:373-376, :560-561; kit.dart:502-505). DESIGN.md mercanın anlamı konusunda kendi içinde çelişkili (:253-255 ile :295-297).
6. **Katmanlar.** 15 üretim UI dosyası infrastructure'ı doğrudan import ediyor (41 import). Durum katmanı (`trainer_store.dart:29`) UI kitine bağlı.
7. **Egzersiz ekranları.** Ortak bir iskelet yok. 36 elle kurulmuş `Scaffold>SafeArea>Column`, 12 farklı alt çubuk boşluğu, 5 oynat düğmesi biçimi, iki dinleme motoru ve iki dikte ailesi var (7. bölüm).
8. **Yerelleştirme.** Kod içinde `tr('TR','EN')` çiftleri kullanılıyor (3.259 çağrı); koro modülünde ayrı bir `CT` sistemi var; ARB yok. Aralık adları üç ayrı tablodan üretiliyor (8.4).
9. **Analitik.** Olaylar sunucuya gitmiyor; D1/D7/D30 merkezi olarak ölçülemiyor (9.4).
10. **Testler.** 342 dosya / 73 bin satır; piksel golden yok. 103 test dosyası erişilemeyen koda dokunuyor.

---

## 1. Erişilebilirlik grafiği

### 1.1 Giriş noktaları (`main()` içeren lib dosyaları)

| Giriş | Tür | Erişilen lib dosyası | Satır |
|---|---|---:|---:|
| `lib/main.dart` | mobil uygulama (`runApp(const TrainerApp())`, main.dart:40) | 305 | 107.874 |
| `lib/main_teacher_dashboard.dart` | öğretmen web panosu (`flutter run -d chrome -t …`, dosya:3-4) | 290 | 104.201 |
| `lib/main_starter_triad_qa.dart` | akor QA girişi (AUDIO_TESTING.md:230) | 19 | 2.408 |
| `lib/exercise_gallery.dart` | tasarım vitrini (dosya:1) | 295 | 105.096 |
| `lib/clap_gallery.dart` | alkış animasyon vitrini (dosya:1) | 91 | 26.018 |
| `lib/dev/mascot_preview.dart` | maskot önizleme (dosya:8) | 91 | 25.158 |

### 1.2 Erişilemeyen dosyalar (üç kademe)

| Kök kümesi | Erişilemeyen dosya | Satır |
|---|---:|---:|
| yalnız `lib/main.dart` | **131** | **28.281** |
| `main.dart` + iki `main_*.dart` | 114 | 24.696 |
| altı girişin hepsi (main + main_* + 3 vitrin) | **98** | **20.878** |

**Kullanıcının "~98 dosya / 21 bin satır" sayısı doğrulandı.** Bu sayı altı girişin hepsi kök alınınca çıkıyor.
**"90'ı yalnız testlerde" kısmı tam tutmuyor.** 98 dosyanın sınıflaması:

| Sınıf | Dosya | Satır |
|---|---:|---:|
| (a) yalnız testlerin eriştiği (tool/integration_test erişmiyor) | **85** | 19.500 |
| (b) hiç kimsenin import etmediği | **4** | 276 |
| (c) `tool/` tarafından kullanılan (dokuzu da testlerden de erişiliyor) | **9** | 1.102 |
| `integration_test/` tarafından kullanılan | 0 | 0 |

Kısacası tam olarak yalnız testlerin eriştiği 85 dosya var. Testlerin eriştiği toplam 94 (a + c). integration_test yalnız üretim dosyalarına dokunuyor.

`main.dart`'tan erişilemeyen ama başka bir girişten erişilen 33 dosya da var (ayrıntı `classes.json`):
- 17 dosya / 3.585 satır yalnız öğretmen panosu ve starter-triad QA girişinden erişiliyor.
- 16 dosya / 3.818 satır yalnız vitrinlerden erişiliyor (`trainer/koro/exercise_designs/*` 13 dosya, `trainer/ui/mascot_motion.dart`, iki galeri dosyası).

### 1.3 Etiket × sınıf matrisi (98 dosya)

| Etiket | (a) yalnız test | (b) hiç kimse | (c) tool | Toplam |
|---|---|---|---|---|
| Eski ekran/özellik (eski `ResoniaApp` kabuğu) | 48 / 12.211 | — | — | **48 / 12.211** |
| Gelecek özellik, ürüne bağlanmamış domain modeli | 16 / 4.173 | — | — | **16 / 4.173** |
| **AKOR**: gelecek özellik, kapalı, silme adayı değil | 13 / 2.373 | 1 / 31 | 2 / 126 | **16 / 2.530** |
| Yalnız test/araç yardımcısı | 6 / 486 | — | 7 / 976 | **13 / 1.462** |
| Ölü kod | 2 / 257 | 3 / 245 | — | **5 / 502** |

Etiketler yol ve dosya başı belge yorumu okunarak elle verildi (`label.py`).

**"Eski kabuk" ne demek:**
- Eski uygulama kökü `ResoniaApp` (lib/app/resonia_app.dart:1, "App shell: loading → guest goal selection → home"). Bu kök `ResoniaTheme.light/dark` (resonia_app.dart:138-139) ve `features/home/home_screen.dart` (1.488 satır) ile kuruluyor.
- `main.dart` artık `TrainerApp` açıyor (main.dart:9, :40). Eski kökü yalnız 7 test dosyası import ediyor.
- `features/` altındaki 40 dosyanın 32'si bu eski kabuğa ait. Kalanlar: 2 AKOR ekranı, 1 starter-triad QA ekranı ve üretimde kalan 5 `features/` dosyası:
  - `rhythm_imitation/rhythm_imitation_screen.dart` ve `rhythm_imitation/transient_alignment.dart`
  - `learning/micro_lesson_screen.dart` ve `learning/next_step_text.dart`
  - `common/ui/resonia_ui.dart`

### 1.4 Erişilemeyen 98 dosyanın tam listesi

"Doğrudan lib importer" sütununda yalnız erişilemeyen dosyalar görünür. Erişilebilir bir dosya bunları import etseydi kendileri de erişilebilir olurdu.


#### ölü kod — 5 dosya, 502 satır

| Dosya | Satır | Erişim | Doğrudan lib importer | Doğrudan test importer | tool importer |
|---|---:|---|---|---:|---|
| lib/domain/models/exercise_attempt.dart | 44 | (b) hiç kimse | — | 0 | — |
| lib/domain/models/skill_progress.dart | 122 | (a) yalnız test | — | 2 | — |
| lib/domain/models/user.dart | 66 | (b) hiç kimse | — | 0 | — |
| lib/trainer/content/did_you_know.dart | 135 | (b) hiç kimse | — | 0 | — |
| lib/trainer/ui/dissolve_on_done.dart | 135 | (a) yalnız test | — | 1 | — |

#### yalnız test/araç yardımcısı — 13 dosya, 1462 satır

| Dosya | Satır | Erişim | Doğrudan lib importer | Doğrudan test importer | tool importer |
|---|---:|---|---|---:|---|
| lib/domain/audio/audio_fixture.dart | 128 | (c) tool/ (+test) | domain/audio/audio_fixture_manifest.dart:1 | 4 | tool/benchmark/pilot_analysis.dart:24 |
| lib/domain/audio/audio_fixture_manifest.dart | 75 | (c) tool/ (+test) | infrastructure/audio/audio_fixture_loader.dart:5 | 3 | tool/benchmark/pilot_analysis.dart:25 |
| lib/domain/audio/latency_estimator.dart | 220 | (c) tool/ (+test) | domain/audio/latency_measurement_session.dart:3, domain/audio/latency_repeat_comparison.dart:1 | 3 | tool/benchmark/latency_observation_report.dart:6 |
| lib/domain/audio/latency_measurement_session.dart | 161 | (c) tool/ (+test) | domain/audio/latency_repeat_comparison.dart:2 | 2 | tool/benchmark/latency_observation_report.dart:7 |
| lib/domain/audio/latency_repeat_comparison.dart | 86 | (a) yalnız test | — | 1 | — |
| lib/domain/audio/melody_analyzer.dart | 72 | (a) yalnız test | infrastructure/audio/mock/mock_melody_analyzer.dart:1 | 1 | — |
| lib/domain/audio/pitch_analyzer.dart | 69 | (c) tool/ (+test) | domain/audio/melody_analyzer.dart:1, domain/scoring/pitch_exercise_scorer.dart:1, features/single_tone_exercise/single_tone_exercise_screen.dart:4 …(+1) | 7 | tool/benchmark/model_benchmark.dart:7 |
| lib/domain/scoring/pitch_exercise_scorer.dart | 187 | (c) tool/ (+test) | features/single_tone_exercise/single_tone_exercise_screen.dart:9 | 4 | tool/benchmark/model_benchmark.dart:9 |
| lib/infrastructure/audio/audio_fixture_loader.dart | 136 | (c) tool/ (+test) | — | 2 | tool/benchmark/pilot_analysis.dart:26 |
| lib/infrastructure/audio/mock/mock_melody_analyzer.dart | 24 | (a) yalnız test | — | 1 | — |
| lib/infrastructure/audio/mock/mock_pitch_analyzer.dart | 159 | (a) yalnız test | features/single_tone_exercise/single_tone_exercise_screen.dart:10 | 4 | — |
| lib/infrastructure/audio/mock/mock_rhythm_analyzer.dart | 11 | (a) yalnız test | — | 1 | — |
| lib/trainer/koro/particle_flow_demo.dart | 134 | (a) yalnız test | — | 1 | — |

#### gelecek özellik (ürüne bağlanmamış domain modeli) — 16 dosya, 4173 satır

| Dosya | Satır | Erişim | Doğrudan lib importer | Doğrudan test importer | tool importer |
|---|---:|---|---|---:|---|
| lib/domain/human_review/human_review_authorization.dart | 59 | (a) yalnız test | domain/human_review/human_review_delivery.dart:1 | 3 | — |
| lib/domain/human_review/human_review_capacity.dart | 315 | (a) yalnız test | — | 1 | — |
| lib/domain/human_review/human_review_case_codec.dart | 194 | (a) yalnız test | domain/human_review/human_review_case_store.dart:1 | 1 | — |
| lib/domain/human_review/human_review_case_store.dart | 335 | (a) yalnız test | — | 1 | — |
| lib/domain/human_review/human_review_credit_ledger.dart | 314 | (a) yalnız test | domain/human_review/human_review_request_binding.dart:1 | 5 | — |
| lib/domain/human_review/human_review_delivery.dart | 263 | (a) yalnız test | domain/human_review/human_review_operations.dart:1 | 2 | — |
| lib/domain/human_review/human_review_feedback.dart | 222 | (a) yalnız test | domain/human_review/human_review_authorization.dart:2, domain/human_review/human_review_delivery.dart:2, domain/human_review/human_review_operations.dart:3 …(+1) | 7 | — |
| lib/domain/human_review/human_review_operations.dart | 805 | (a) yalnız test | domain/human_review/human_review_case_codec.dart:4, domain/human_review/human_review_case_store.dart:2 | 3 | — |
| lib/domain/human_review/human_review_qualification.dart | 168 | (a) yalnız test | domain/human_review/human_review_authorization.dart:3, domain/human_review/human_review_delivery.dart:3 | 4 | — |
| lib/domain/human_review/human_review_request_binding.dart | 28 | (a) yalnız test | domain/human_review/human_review_operations.dart:4 | 4 | — |
| lib/domain/learning/micro_lesson_codec.dart | 154 | (a) yalnız test | — | 1 | — |
| lib/domain/learning/weekly_practice_report.dart | 121 | (a) yalnız test | domain/teaching/classroom_contract.dart:1, domain/teaching/classroom_contract_codec.dart:3, features/skill_map/skill_map_screen.dart:12 | 4 | — |
| lib/domain/social/peer_comparison.dart | 260 | (a) yalnız test | — | 1 | — |
| lib/domain/teaching/classroom_contract.dart | 302 | (a) yalnız test | domain/teaching/classroom_contract_codec.dart:4, domain/teaching/classroom_draft_store.dart:1 | 3 | — |
| lib/domain/teaching/classroom_contract_codec.dart | 346 | (a) yalnız test | domain/teaching/classroom_draft_store.dart:2 | 1 | — |
| lib/domain/teaching/classroom_draft_store.dart | 287 | (a) yalnız test | — | 1 | — |

#### eski ekran/özellik (eski ResoniaApp kabuğu) — 48 dosya, 12211 satır

| Dosya | Satır | Erişim | Doğrudan lib importer | Doğrudan test importer | tool importer |
|---|---:|---|---|---:|---|
| lib/app/app_channel.dart | 25 | (a) yalnız test | app/resonia_app.dart:19, features/home/home_screen.dart:4, features/settings/settings_screen.dart:4 | 4 | — |
| lib/app/resonia_app.dart | 215 | (a) yalnız test | — | 7 | — |
| lib/application/app_shell_controller.dart | 96 | (a) yalnız test | app/resonia_app.dart:3, features/settings/settings_screen.dart:7 | 3 | — |
| lib/application/audio_lab_controller.dart | 509 | (a) yalnız test | features/audio_lab/audio_lab_screen.dart:4 | 3 | — |
| lib/application/data_export.dart | 187 | (a) yalnız test | features/settings/data_transfer_screen.dart:5 | 2 | — |
| lib/application/interval_controller.dart | 286 | (a) yalnız test | features/interval/interval_screen.dart:6 | 1 | — |
| lib/application/melody_practice_playback.dart | 150 | (a) yalnız test | features/melody/melody_practice_screen.dart:8 | 1 | — |
| lib/application/pitch_comparison_controller.dart | 290 | (a) yalnız test | features/pitch_comparison/pitch_comparison_screen.dart:6 | 1 | — |
| lib/application/profile_repository.dart | 29 | (a) yalnız test | app/resonia_app.dart:5, application/app_shell_controller.dart:4, infrastructure/storage/file_profile_repository.dart:5 | 11 | — |
| lib/application/review_playback.dart | 125 | (a) yalnız test | application/interval_controller.dart:9, application/pitch_comparison_controller.dart:9, features/interval/interval_screen.dart:7 …(+1) | 1 | — |
| lib/domain/audio/live_visual_feedback.dart | 41 | (a) yalnız test | features/common/live_pitch_feedback_field.dart:5 | 1 | — |
| lib/domain/audio/visual_feedback_frame.dart | 53 | (a) yalnız test | domain/audio/live_visual_feedback.dart:2, features/chord_exercise/chord_diagnostic_screen.dart:13, features/common/live_pitch_feedback_field.dart:6 …(+2) | 3 | — |
| lib/domain/learning/practice_resume.dart | 56 | (a) yalnız test | features/home/home_screen.dart:12 | 1 | — |
| lib/domain/learning/skill_report.dart | 60 | (a) yalnız test | features/skill_map/skill_map_screen.dart:10 | 1 | — |
| lib/domain/learning/starting_check.dart | 107 | (a) yalnız test | features/home/home_screen.dart:15, features/onboarding/starting_check_screen.dart:7 | 1 | — |
| lib/features/audio_lab/audio_lab_screen.dart | 405 | (a) yalnız test | features/home/home_screen.dart:17 | 3 | — |
| lib/features/common/content_status_panel.dart | 64 | (a) yalnız test | features/chord_exercise/chord_placeholder_screen.dart:6, features/daily_plan/daily_plan_screen.dart:12, features/history/history_screen.dart:8 …(+3) | 1 | — |
| lib/features/common/foreground_refresh_state.dart | 43 | (a) yalnız test | features/daily_plan/daily_plan_screen.dart:13, features/history/history_screen.dart:9, features/home/home_screen.dart:20 …(+2) | 0 | — |
| lib/features/common/input_level_meter.dart | 200 | (a) yalnız test | features/audio_lab/audio_lab_screen.dart:11 | 2 | — |
| lib/features/common/live_pitch_feedback_field.dart | 86 | (a) yalnız test | features/chord_exercise/chord_diagnostic_screen.dart:16, features/single_tone_session/single_tone_session_screen.dart:14 | 0 | — |
| lib/features/common/pitch_feedback_field.dart | 194 | (a) yalnız test | features/common/live_pitch_feedback_field.dart:8, features/single_tone_session/single_tone_session_screen.dart:15 | 1 | — |
| lib/features/common/sound/playback_visual.dart | 96 | (a) yalnız test | features/common/sound/waveform_playback_view.dart:8, features/interval/interval_screen.dart:16, features/pitch_comparison/pitch_comparison_screen.dart:16 | 1 | — |
| lib/features/common/sound/waveform_playback_view.dart | 258 | (a) yalnız test | features/interval/interval_screen.dart:17, features/pitch_comparison/pitch_comparison_screen.dart:17 | 1 | — |
| lib/features/common/ui/answer_comparison_card.dart | 133 | (a) yalnız test | features/interval/interval_screen.dart:19, features/pitch_comparison/pitch_comparison_screen.dart:19 | 3 | — |
| lib/features/common/ui/microphone_permission_recovery_card.dart | 101 | (a) yalnız test | features/audio_lab/audio_lab_screen.dart:13, features/melody/melody_session_screen.dart:14, features/single_tone_session/single_tone_session_screen.dart:17 | 1 | — |
| lib/features/daily_plan/daily_plan_screen.dart | 334 | (a) yalnız test | features/home/home_screen.dart:22 | 2 | — |
| lib/features/history/history_screen.dart | 366 | (a) yalnız test | features/home/home_screen.dart:23, features/settings/settings_screen.dart:13 | 5 | — |
| lib/features/home/home_data.dart | 159 | (a) yalnız test | features/home/home_screen.dart:36, features/home/recent_practice_card.dart:5, features/home/skill_path.dart:7 | 3 | — |
| lib/features/home/home_screen.dart | 1488 | (a) yalnız test | app/resonia_app.dart:9 | 6 | — |
| lib/features/home/recent_practice_card.dart | 148 | (a) yalnız test | features/home/home_screen.dart:37 | 1 | — |
| lib/features/home/skill_path.dart | 441 | (a) yalnız test | features/home/home_screen.dart:38 | 2 | — |
| lib/features/interval/interval_screen.dart | 484 | (a) yalnız test | features/home/home_screen.dart:24, features/learning/exercise_launcher.dart:5 | 3 | — |
| lib/features/learning/exercise_launcher.dart | 31 | (a) yalnız test | features/daily_plan/daily_plan_screen.dart:10, features/home/home_screen.dart:25, features/onboarding/starting_check_screen.dart:12 …(+1) | 0 | — |
| lib/features/melody/ghost_ribbon.dart | 526 | (a) yalnız test | features/melody/melody_session_screen.dart:15 | 1 | — |
| lib/features/melody/melody_candidate_comparison_card.dart | 139 | (a) yalnız test | features/melody/melody_session_screen.dart:16 | 1 | — |
| lib/features/melody/melody_practice_screen.dart | 416 | (a) yalnız test | features/melody/melody_session_screen.dart:17 | 2 | — |
| lib/features/melody/melody_session_screen.dart | 478 | (a) yalnız test | features/home/home_screen.dart:28 | 2 | — |
| lib/features/onboarding/goal_selection_screen.dart | 248 | (a) yalnız test | features/home/home_screen.dart:29, features/onboarding/guest_onboarding_screen.dart:8, features/settings/settings_screen.dart:14 | 0 | — |
| lib/features/onboarding/guest_onboarding_screen.dart | 174 | (a) yalnız test | app/resonia_app.dart:10 | 1 | — |
| lib/features/onboarding/starting_check_screen.dart | 193 | (a) yalnız test | features/home/home_screen.dart:30 | 1 | — |
| lib/features/pitch_comparison/pitch_comparison_screen.dart | 444 | (a) yalnız test | features/home/home_screen.dart:31, features/learning/exercise_launcher.dart:6 | 3 | — |
| lib/features/settings/data_transfer_screen.dart | 281 | (a) yalnız test | features/settings/settings_screen.dart:15 | 1 | — |
| lib/features/settings/reminder_settings_card.dart | 207 | (a) yalnız test | features/settings/settings_screen.dart:16 | 1 | — |
| lib/features/settings/settings_screen.dart | 389 | (a) yalnız test | app/resonia_app.dart:11 | 2 | — |
| lib/features/single_tone_exercise/single_tone_exercise_screen.dart | 406 | (a) yalnız test | features/home/home_screen.dart:33 | 1 | — |
| lib/features/single_tone_session/single_tone_session_screen.dart | 504 | (a) yalnız test | features/home/home_screen.dart:34 | 3 | — |
| lib/features/skill_map/skill_map_screen.dart | 503 | (a) yalnız test | features/home/home_screen.dart:35 | 3 | — |
| lib/infrastructure/storage/file_profile_repository.dart | 43 | (a) yalnız test | app/resonia_app.dart:16 | 1 | — |

#### gelecek özellik — AKOR (kapalı, silme adayı değil) — 16 dosya, 2530 satır

| Dosya | Satır | Erişim | Doğrudan lib importer | Doğrudan test importer | tool importer |
|---|---:|---|---|---:|---|
| lib/app/chord_diagnostic_attempt_composer.dart | 112 | (a) yalnız test | app/mobile_chord_diagnostic_attempt.dart:8 | 1 | — |
| lib/app/chord_reference_session_composer.dart | 63 | (a) yalnız test | app/chord_diagnostic_attempt_composer.dart:11 | 1 | — |
| lib/app/mobile_chord_diagnostic_attempt.dart | 31 | (b) hiç kimse | — | 0 | — |
| lib/application/chord_reference_session.dart | 245 | (a) yalnız test | app/chord_diagnostic_attempt_composer.dart:1, app/chord_reference_session_composer.dart:1, application/chord_response_capture_session.dart:8 | 5 | — |
| lib/application/chord_response_attempt_coordinator.dart | 203 | (a) yalnız test | app/chord_diagnostic_attempt_composer.dart:2, app/mobile_chord_diagnostic_attempt.dart:1, features/chord_exercise/chord_diagnostic_screen.dart:6 | 3 | — |
| lib/application/chord_response_capture_session.dart | 524 | (a) yalnız test | app/chord_diagnostic_attempt_composer.dart:3, application/chord_response_attempt_coordinator.dart:7, application/chord_response_diagnostic_analyzer.dart:7 …(+1) | 4 | — |
| lib/application/chord_response_diagnostic_analyzer.dart | 117 | (a) yalnız test | app/chord_diagnostic_attempt_composer.dart:4, application/chord_response_attempt_coordinator.dart:8, features/chord_exercise/chord_diagnostic_screen.dart:8 | 3 | — |
| lib/application/starter_triad_release_gate.dart | 54 | (c) tool/ (+test) | infrastructure/audio/starter_triad_approval_reader.dart:4 | 1 | tool/benchmark/starter_triad_preflight.dart:4 |
| lib/domain/audio/chord_recording_catalog.dart | 64 | (a) yalnız test | features/chord_exercise/chord_placeholder_screen.dart:3, infrastructure/audio/asset_chord_recording_catalog.dart:5 | 2 | — |
| lib/domain/audio/chord_response_matcher.dart | 218 | (a) yalnız test | application/chord_response_diagnostic_analyzer.dart:2, features/chord_exercise/chord_diagnostic_screen.dart:11 | 3 | — |
| lib/domain/audio/piano_chord_reference.dart | 112 | (a) yalnız test | infrastructure/audio/piano_chord_renderer.dart:3 | 3 | — |
| lib/features/chord_exercise/chord_diagnostic_screen.dart | 408 | (a) yalnız test | — | 1 | — |
| lib/features/chord_exercise/chord_placeholder_screen.dart | 164 | (a) yalnız test | features/home/home_screen.dart:18 | 1 | — |
| lib/infrastructure/audio/asset_chord_recording_catalog.dart | 23 | (a) yalnız test | features/chord_exercise/chord_placeholder_screen.dart:4 | 1 | — |
| lib/infrastructure/audio/piano_chord_renderer.dart | 120 | (a) yalnız test | — | 1 | — |
| lib/infrastructure/audio/starter_triad_approval_reader.dart | 72 | (c) tool/ (+test) | — | 1 | tool/benchmark/starter_triad_preflight.dart:8 |

### 1.5 AKOR (2/3/4 sesli) dosyaları: ayrı işaret, silme adayı değil

AGENTS.md'ye göre kayıtlar gelince kullanıcıyla birlikte incelenecek. Bu dosyalar o güne kadar dokunulmadan kalmalı.

**main.dart'tan erişilemeyen 16 dosya (2.530 satır):**
- **Hazır kayıt klasörü kataloğu.** AGENTS.md'deki yönle birebir örtüşüyor.
  - `domain/audio/chord_recording_catalog.dart` (64)
  - `infrastructure/audio/asset_chord_recording_catalog.dart` (23)
  - `features/chord_exercise/chord_placeholder_screen.dart` (164): "Prerecorded chord placeholders only: no permission, player or scorer"
  - Asset kataloğu `assets/audio/piano/chords/catalog.json`: üç slot `"status": "awaiting_recording"`. `2-notes/`, `3-notes/` ve `4-notes/` klasörlerinde yalnız README var.
- **Öğrencinin notaları sırayla tekrar etmesi.** Kayıt ve analiz zinciri:
  - `application/chord_reference_session.dart` (245), "reviewed 2/3/4-note piano reference"
  - `application/chord_response_capture_session.dart` (524)
  - `application/chord_response_attempt_coordinator.dart` (203)
  - `application/chord_response_diagnostic_analyzer.dart` (117)
  - `domain/audio/chord_response_matcher.dart` (218), "sequential monophonic candidates"
  - `domain/audio/piano_chord_reference.dart` (112)
  - `features/chord_exercise/chord_diagnostic_screen.dart` (408)
  - `app/chord_diagnostic_attempt_composer.dart` (112) ve `app/chord_reference_session_composer.dart` (63)
  - `app/mobile_chord_diagnostic_attempt.dart` (31). Bu dosyayı hiç kimse import etmiyor.
- **Tekil sample miksi.** `infrastructure/audio/piano_chord_renderer.dart` (120). AGENTS.md "tekil sample mix ana yol değildir" diyor. Kayıt incelemesinde açıkça ele alınmalı.
- **Starter-triad sürüm kapısı.** Yalnız `tool/benchmark/starter_triad_preflight.dart` kullanıyor:
  - `application/starter_triad_release_gate.dart` (54)
  - `infrastructure/audio/starter_triad_approval_reader.dart` (72)

**Yalnız `main_starter_triad_qa.dart` girişinden erişilen 9 dosya (1.377 satır):** `starter_triad_practice*.dart`, `reviewed_chord_recording_manifest.dart`, `starter_triad_recording_plan.dart`, `starter_triad_round.dart`, `starter_triad_qa_screen.dart`, `reviewed_chord_bank_loader.dart`, `reviewed_chord_recording_loader.dart` ve giriş dosyasının kendisi.

**Üretimdeki kapalı yer tutucular:**
- `lib/trainer/koro/koro_hub.dart:421-440` `_SoonRow`: `Key('lib_soon_chords')`, opaklık 0.7, düğme değil. Metni "2 / 3 / 4 sesli tekrar".
- `lib/trainer/domain/pro_plan.dart:25` `ProFeature.chordEcho`.

Not: üretimdeki `trainer/koro/voice_count.dart` "kaç ses" algı alıştırması sentetik ton kullanıyor ve dosya bunu açıkça yazıyor ("not the recorded-piano repeat exercise", :20). Bu akor tekrar yolu sayılmadı.

### 1.6 Test bağı: silmenin testlere etkisi

**Erişilemeyen dosyalara dokunan testler:** 103 test dosyası en az bir erişilemeyen lib dosyasını doğrudan import ediyor (`tests_unreach.json`).
- 13 test dosyası (2.185 satır) yalnız erişilemeyen dosyaları import ediyor. Bunlar kodla birlikte gider.
- 90 test dosyası (18.937 satır) karışık: hem üretim hem erişilemeyen dosya import ediyor.

**Eski kabuk üzerinden üretim davranışı test eden dosyalar.** Eski kabuk silinmeden önce bunlar yeniden yazılmalı:
- `test/application/error_log_test.dart:7-12`: üretimdeki `error_handling` ve `error_log` dosyalarını eski `settings_screen`, `app_shell_controller` ve `profile_repository` üzerinden sınıyor.
- `test/features/accessibility_guidelines_test.dart:3-13`: üretimdeki `rhythm_imitation_screen`'i 6 eski ekranla birlikte sınıyor.
- `test/widget_test.dart:6-11`: `resonia_ui`, `resonia_theme` ve `app_icons` dosyalarını eski `single_tone_exercise_screen` ile sınıyor.
- `test/features/micro_lesson_screen_test.dart:8-9`: üretimdeki `micro_lesson_screen` ile eski `skill_map_screen` birlikte.

**Üretimde karşılığı olmayan davranış:** öğrenci verisini dışa/içe aktarma.
- Bu iş yalnız eski kabukta var: `application/data_export.dart:10` `LocalDataExport` ve `features/settings/data_transfer_screen.dart`.
- Testleri: `data_export_test.dart` (233 satır) ve `data_transfer_screen_test.dart` (490 satır).
- `lib/trainer` ve `lib/choir` içinde karşılığı bulunamadı (grep 0). Kişisel veri dışa aktarımı istenip istenmediği ürün kararı. Bu kararsız silinmemeli.

### 1.7 Üretim dosyalarının içindeki ölü semboller

Tüm lib, test, tool ve integration_test'te sınıf adı yalnız bildirimde ve kendi `const` kurucusunda geçiyor. Liste grep ile tek tek doğrulandı.

| Sembol | Konum | Satır |
|---|---|---:|
| `HeroPill` | lib/trainer/ui/kit.dart:1188 | 21 |
| `BulletCard` | lib/trainer/ui/kit.dart:1991 | 28 |
| `PageGlow` | lib/trainer/ui/kit.dart:2432 | 17 |
| `WeekHeader` | lib/trainer/koro/exercise_tab_parts.dart:29 | 134 |
| `StageSquare` | lib/trainer/koro/exercise_tab_parts.dart:579 | 90 |
| `GlassOrb` | lib/trainer/ui/glass.dart:121 | 91 |
| `ArcGauge` ve `_ArcPainter` | lib/trainer/ui/glass.dart:55, :88 | 62 |
| `OrbBreathFlow` ve `breathFlowPreview` | lib/trainer/ui/breath_flow.dart:435, :428 | 46 |
| `AppearanceButton` | lib/trainer/settings/settings_tab.dart:81 | 44 |
| `StudyPageHeader` ve `StudyDetailLink` | lib/trainer/ui/study_page_header.dart:8, :79 | 100 |
| `GuideBird` | lib/trainer/ui/motion.dart:474 | 18 |
| `MascotBadge` | lib/trainer/ui/motion.dart:649 | 32 |
| `MascotAvatar` | lib/trainer/ui/mascot_catalog.dart:223 | 19 |

Toplam yaklaşık **700 satır**. Bunlara yalnız bu sınıfların kullandığı private yardımcılar da eklenebilir; o kısım ölçülmedi.

Fonksiyon ve değişken adaylarını rapora almadım. Sezgisel tarama string interpolasyonunun içindeki kullanımları kaçırıyordu (ör. `singSourceLabel`, `attemptText`).

### 1.8 Güvenli silme sırası (öneri; toplu silme önerilmiyor)

Her adım ayrı bir değişiklik olmalı. Her adımdan sonra `dart tool/quality_check.dart` çalıştırılmalı.

1. **Hiç kimsenin kullanmadığı, testi de olmayan dosyalar:**
   - `lib/domain/models/exercise_attempt.dart` (44)
   - `lib/domain/models/user.dart` (66)
   - `lib/trainer/content/did_you_know.dart` (135)
   
   Test etkisi yok. `mobile_chord_diagnostic_attempt.dart` da hiç kimsenin kullanmadığı grupta ama AKOR olduğu için **hariç**.
2. **1.7'deki doğrulanmış ölü widget'lar** (~700 satır). Hiçbirinin testi yok.
3. **Yalnız kendi testi olan ölü kod:**
   - `lib/trainer/ui/dissolve_on_done.dart` ile `test/trainer/dissolve_on_done_test.dart`
   - `lib/domain/models/skill_progress.dart` ile `test/domain/models/skill_progress_test.dart`. Ayrıca `result_evidence_test.dart:7`'deki import ayıklanmalı.
4. **Eski kabuk** (48 dosya / 12.211 satır), yapraktan köke doğru:
   1. Önce 1.6'daki dört karışık test, üretim ekranları üzerinden yeniden yazılır.
   2. Sonra yaprak ekranlar kendi testleriyle birlikte kalkar: audio_lab, interval/pitch_comparison, melody, single_tone_session, daily_plan/history/skill_map, onboarding.
   3. Bunlarla birlikte kalkanlar: controller'lar (`audio_lab_controller`, `interval_controller`, `pitch_comparison_controller`, `melody_practice_playback`, `review_playback`) ve `features/common/*` yardımcıları.
   4. En son kök kalkar: `home_screen.dart`, `resonia_app.dart`, `app_channel.dart`, `app_shell_controller.dart`, `profile_repository.dart` ve `file_profile_repository.dart`.
   
   `data_export` ve `data_transfer_screen` ancak 1.6'daki ürün kararından sonra ele alınmalı. `resonia_ui.dart` ise `rhythm_imitation_screen` ile `micro_lesson_screen` taşınana kadar kalmalı (4. bölüm).
5. **Ürün kararı gerektiren, silme önerilmeyen grup** ("gelecek özellik", 16 dosya / 4.173 satır):
   - `domain/human_review/*` içinde erişilemeyen 10 dosya (2.703 satır; HUM-*). Aynı klasördeki `human_review_draft.dart` üretimde.
   - `domain/teaching/*` (3 dosya / 935 satır; TEACH-01)
   - `domain/social/peer_comparison.dart`
   - `domain/learning/micro_lesson_codec.dart`
   - `domain/learning/weekly_practice_report.dart`
6. **Dokunulmaması gerekenler:**
   - AKOR (16 + 9 dosya).
   - `tool/benchmark` araçlarının kullandığı dosyalar: `audio_fixture*`, `latency_*`, `pitch_analyzer`, `pitch_exercise_scorer`, `audio_fixture_loader`. `tool/benchmark` 11 betik içeriyor ve AUDIO_TESTING.md iş akışının parçası.
   - Test mock'ları (`infrastructure/audio/mock/*`). Bunların üretimden erişilemiyor olması, AGENTS.md'nin "mock/gerçek karıştırma" kuralına uygun.

---

## 2. En büyük 25 lib dosyası


| # | Dosya | Satır | Erişim | lib içi importer sayısı |
|---:|---|---:|---|---:|
| 1 | lib/trainer/home/home_shell.dart | 3626 | üretim | 5 |
| 2 | lib/trainer/ui/kit.dart | 2448 | üretim | 121 |
| 3 | lib/trainer/domain/learning_package.dart | 2384 | üretim | 10 |
| 4 | lib/trainer/learn/package_flow.dart | 2035 | üretim | 4 |
| 5 | lib/trainer/koro/clap_rhythm.dart | 1951 | üretim | 8 |
| 6 | lib/trainer/koro/range_test.dart | 1933 | üretim | 5 |
| 7 | lib/trainer/quiz/quiz_view.dart | 1787 | üretim | 8 |
| 8 | lib/trainer/state/trainer_store.dart | 1729 | üretim | 28 |
| 9 | lib/trainer/learn/lesson_flow.dart | 1590 | üretim | 5 |
| 10 | lib/features/rhythm_imitation/rhythm_imitation_screen.dart | 1564 | üretim | 5 |
| 11 | lib/trainer/onboarding/onboarding_flow.dart | 1548 | üretim | 1 |
| 12 | lib/trainer/stats/stats_tab.dart | 1509 | üretim | 4 |
| 13 | lib/features/home/home_screen.dart | 1488 | yalnız test | 1 |
| 14 | lib/trainer/koro/melody_echo.dart | 1483 | üretim | 9 |
| 15 | lib/teacher_review/teacher_dashboard.dart | 1386 | öğretmen/QA girişi | 1 |
| 16 | lib/choir/data/choir_store.dart | 1350 | üretim | 10 |
| 17 | lib/trainer/settings/settings_tab.dart | 1339 | üretim | 3 |
| 18 | lib/choir/app/choir_text.dart | 1330 | üretim | 20 |
| 19 | lib/trainer/learn/dictation_pages.dart | 1177 | üretim | 1 |
| 20 | lib/trainer/ui/motion.dart | 1136 | üretim | 14 |
| 21 | lib/trainer/learn/pitch_sing_card.dart | 1121 | üretim | 2 |
| 22 | lib/trainer/koro/clap_stage.dart | 1085 | üretim | 2 |
| 23 | lib/infrastructure/purchases/purchase_service.dart | 1063 | üretim | 3 |
| 24 | lib/trainer/learn/listen_choice_screen.dart | 1062 | üretim | 1 |
| 25 | lib/trainer/learn/session_end.dart | 1046 | üretim | 2 |

"lib içi importer" = bu dosyayı doğrudan import eden lib dosyası sayısı (`fanin.json`). İlk 25 dosyanın 23'ü üretimde. 13. sıradaki `features/home/home_screen.dart` yalnız testlerden, 15. sıradaki `teacher_dashboard.dart` yalnız öğretmen panosu girişinden erişiliyor.

### 2.1 `lib/trainer/home/home_shell.dart` (3.626 satır, 63 üst düzey bildirim, 46 import)

Sorumluluk grupları (satır aralıkları `decls.py` çıktısından):

| Grup | Üst düzey bildirimler (satır) | ~Satır | Önerilen yeni dosya |
|---|---|---:|---|
| Sekme kabuğu ve alt çubuk | `HomeShell` :50, `_HomeShellState` :56-289 (4 sekme `_voiceTabs` :148-174), `choirIsPressing` :294, `_StageBehind` :303, `_ModeBar` :323-517, `_navOn` :523, `_NavBar` :530-695 | 646 | `home_shell.dart` (kalır), `home_nav_bar.dart` |
| Rota başlatma eylemleri | `lessonShare` :704, `focusTrainer` :709, `startTodaySession` :734, `beginTodayRoute` :782, `beginPlacement` :1174 | ~110 | `today_actions.dart` |
| **Bugün planını kuran mantık** (UI değil) | `_VoiceStep` :798, `choirListeningDay` :802, `currentSingStep` :808, **`todaySteps` :818-1079 (262 satır)**, `_packageStep` :1084-1170, `weakStepAnswers` :3485 | ~375 | var olan `trainer/home/today_steps.dart` (278 satır, `TodayStep` modeli burada) ya da yeni `today_plan.dart` |
| Bugün metinleri | `todayStepsHeading` :1317, `todaySummaryLine` :1333, `todayNextLine` :1348, `_dateLine` :3260 | ~80 | `today_copy.dart` |
| Bugün sekmesi kökü | `PlayTab` :765, `_PlayTabState` :1195, `_RoundAction` :1237, `_todayAction` :1288, `_stepMascot` :1372 | ~140 | `play_tab.dart` |
| Bugün başlığı | `_TodayBoard` :1385, `_TodayHeader` :1469, `_StreakPill` :1535, `_GoalRingProfile` :1588 | ~245 | `today_header.dart` |
| Kart destesi | `_DeckPhysics` :1633, `_TodayDeck`/`State` :1675-1849, `_deckDisc` :1852, `_deckChip` :1866, `_StepCard` :1891-2054, `_StepArtwork` :2056, `_DeckStart` :2097, `_DoneCard` :2150 | ~595 | `today_deck.dart` |
| XP merdiveni | `_XpLadder` :2232, `_LadderTrack` :2331, `_LadderNode` :2423, `_GhostPill` :2478 | ~280 | `xp_ladder.dart` |
| Plan ayrıntısı (bugün/yarın/rutin) | `_TodayDetails`/`State` :2519-2646, `_PlanTabBar` :2649, `_PlanToday` :2713, `_TimelineRow` :2783-2964, `_PlanTomorrow` :2967, `_daysThisWeek` :3025, `_RoutineList` :3039, `_RoutineRow` :3104 | ~645 | `today_details.dart` |
| Hatırlatma dürtüsü | `reminderNudgeDue` :3169, `_ReminderNudge`/`State` :3174-3257 | ~90 | `reminder_nudge.dart` |
| Koro kartları | `_ChoirEvent` :3284, `_ChoirDue` :3358, `showVoicePartSheet` :3428, `_PartLink` :3604 | ~220 | `home_choir_cards.dart` |
| Oturum, yeniden test, hazır olmayan içerik | `SessionPicker` :3489, `_RetestCard` :3531, `_PendingContent` :3574 | ~115 | `today_extras.dart` |

Dış kullanım:
- `HomeShell`: trainer_app.dart
- `focusTrainer`: exam_plan_view, exercise_catalog, settings_tab
- `todaySteps`: week_plan_screen, ayrıca 4 test
- `beginPlacement`: trainer_app, settings_tab
- `showVoicePartSheet`: settings_tab
- `lessonShare`: exercise_catalog
- `beginTodayRoute`: trainer_app

Bölme notları:
- Repoda hiç `part`/`part of` yok (grep 0). Private `_X` sınıfları başka dosyaya ancak public yapılarak ya da `part` ile taşınabilir.
- Dış sözleşmeyi bozmadan başlamanın yolu: `home_shell.dart`'ı barrel olarak bırakıp taşınan public sembolleri ondan `export` etmek. Böylece import satırları değişmez.
- `todaySteps` saf mantık (TrainerStore → `List<TodayStep>`) ve 4 testi var. İlk taşınacak aday bu.

### 2.2 `lib/trainer/ui/kit.dart` (2.448 satır)

Dışa açtıkları:
- 33 public widget
- 5 tip/token: `TrainerBrightness`, `TrainerPalette`, `TC`, `TT`, `HeroOrbs`
- 12 fonksiyon: `toneAt`, `trainerColor`, `skillTone`, `trainerIcon`, `soft`, `trainerStatusBar`, `trainerTheme`, `trCaps`, `tapHaptic`, `showTrainerSheet`, `confirmDialog`, `highlighted`
- `app_icons.dart`'ı yeniden dışa aktarıyor (kit.dart:12)

121 lib dosyası import ediyor (104'ü üretimde).

| Grup | Bildirimler (satır) | ~Satır | Önerilen dosya |
|---|---|---:|---|
| Renk paleti ve token'lar | `TrainerBrightness` :19, `TrainerPalette` :34-312 (59 alan; `dark` :166, `light` :240), `TC` :317-448, `toneAt` :452, `skillTone` :502, `trainerColor` :497, `trainerIcon` :510, `_shade` :518, `soft` :523 | ~500 | `ui/tokens/palette.dart`, `ui/tokens/colors.dart` |
| Tema | `trainerStatusBar` :528, `trainerTheme` :534-635, `_ThumbDot` :638 | ~140 | `ui/tokens/theme.dart` |
| Tipografi | `TT` :673-770, `trCaps` :774 | ~100 | `ui/tokens/typography.dart` |
| Düğmeler | `tapHaptic` :779, `BigButton`(+State, `_Dots`) :799-1020, `TextLink` :1022, `SoftButton` :1038, `BackSquare` :1212 | ~270 | `ui/buttons.dart` |
| Giriş düğmeleri | `AppleSignInButton` :924, `GoogleSignInButton` :949 | ~55 | `ui/auth_buttons.dart` |
| Kartlar ve yüzeyler | `HeroCard` :1069, `HeroOrbs`/`_Orb` :1152-1185, `HeroPill` :1188 (ölü), `AppCard` :1433, `DeckCard`(+State) :1523-1602, `TiltTag` :1605, `BulletCard` :1991 (ölü), `StatTile` :2142-2278, `RowGroup` :2281, `GroupRow` :2305, `PageGlow` :2432 (ölü) | ~700 | `ui/cards.dart` |
| Başlıklar | `CrumbBar` :1251, `PageTitle` :1286, `VocalartWordmark` :1335, `TopBar` :1362-1431, `SectionHead` :2389 | ~230 | `ui/headers.dart` |
| Seçim ve girdi | `OptionChip` :1626, `TrainerBadge` :1688, `ChoiceTile` :1709, `_Indicator` :1793, `Segmented` :1820 | ~270 | `ui/choices.dart` |
| İlerleme | `ProgressBar` :1303, `PageDots` :2064 | ~55 | `ui/progress.dart` |
| Sayfa ve diyalog | `showTrainerSheet` :1898, `confirmDialog` :1939 | ~70 | `ui/sheets.dart` |
| İçerik yardımcıları | `ToneIcon` :459, `IconDisc` :481, `FitOrScroll` :785, `Tag` :1968, `highlighted` :2020, `TipRow` :2092, `TintIcon` :2120 | ~170 | `ui/content.dart` |

Üretimde en çok kullanılanlar (dosya sayısı / referans):

| Sembol | Dosya | Referans |
|---|---:|---:|
| `TC` | 101 | 1.515 |
| `TT` | 91 | 847 |
| `BigButton` | 52 | 148 |
| `AppCard` | 50 | 106 |
| `TextLink` | 39 | 83 |
| `SoftButton` | 19 | 30 |

29 üretim dosyası kit'ten widget almıyor, yalnız `TC`/`TT`/`trCaps`/`tapHaptic`/`soft` kullanıyor.

Öneri: `kit.dart` barrel olarak kalsın ve yeni dosyaları `export` etsin. Böylece 121 import satırı değişmez.

### 2.3 `lib/trainer/domain/learning_package.dart` (2.384 satır)

| Grup | Bildirimler (satır) | ~Satır | Önerilen dosya |
|---|---|---:|---|
| Paket modeli | `PackageSkill`(+ext) :32-54, `PackageTaskKind` :68, `practiceOnlyKinds` :84, `PackageTask` :96-164, `UnscoredSingExercise` :169, `PackageStepKind` :196, `CheckPart` :200, `PackageStep` :206-244, `consolidation*` :246-265, `PackageLevel` :267-305, `LearningPackage` :307-352 | ~320 | `learning_package_model.dart` |
| Program kataloğu ve imleç fonksiyonları | 6 paket kimliği :354-359, `_packages` :362, `learningPackages` :366, `_buildProgramme` :371, `programmeLevels` :384, `comingLevel*` :389-427, `packageOfLevel` :430, `programmeCursor` :443-475, `daysBetween` :478, `nextPackageAfter` :489, `packageById` :495 | ~145 | `programme.dart` |
| **İçerik verisi** (6 paket) | `_musicIntro` :503-687 (185), `_stepsLeaps` :695-913 (219), `_tonalCentre` :1003-1226 (224), `_colours` :1229-1421 (193), `_progressionsModes` :1425-1626 (202), `_mixedRehearsal` :1630-1845 (216); kurucu yardımcıları `_step`/`_conceptStep`/`_singStep`/`_check` :927-984, kısaltmalar :986-999 | ~1.350 | `packages/content/<paket>.dart` (6 dosya) ve `packages/content/builders.dart` |
| Defter ve imleç (kalıcı veri) | `PracticeMark` :1850, `CheckMark` :1896, `PackageLedger` :1936-2110 (toJson :2068, fromJson :2081), `checkNeedsMastered` :2118, `levelCheckOpen` :2122, `PackageCursor` :2133-2384 | ~535 | `package_ledger.dart`, `package_cursor.dart` |

Risk: paket, adım ve seviye kimlikleri ile `PackageLedger.toJson` anahtarları TrainerStore'daki `'packages'` belgesinde saklanıyor (3. bölüm).
- Taşıma sırasında kimlik string'leri değişmemeli.
- İçerik dosyaları private kurucu yardımcılarına bağlı. Ya bu yardımcılar public yapılmalı ya da `part` kullanılmalı.

### 2.4 `lib/trainer/learn/package_flow.dart` (2.035 satır)

| Grup | Bildirimler (satır) | ~Satır | Önerilen dosya |
|---|---|---:|---|
| Test kancaları ve geçmiş sarmalayıcısı | `packagePlayerOverride` :41, `_player` :43, `packageRandomOverride` :52, `PackageHistoryTap` :57-81, `fallbackPackageHistory` :84, `_historyOf` :86 | ~50 | `package_runtime.dart` |
| Adım → egzersiz yönlendirici | `packageExercise` :90-412 (323 satır, ListenChoice/Melody/Rhythm/Dictation ekranlarını seçiyor), `mixedChoiceScreen` :417-476, `_criterion` :479, `_timedCriterion` :485 | ~405 | `package_exercise_router.dart` |
| Adım etiketleri ve ikonları | `_stepLabel` :496-509 (ikinci aralık adı tablosu, 8. bölüm), `_upperNote` :512, `_stepExample` :529, `_stepIcon` :539, `_skillIcon` :546, `_shapeLabel` :557, `_shapeIcon` :564 | ~75 | `step_labels.dart` (aralık adı tek kaynağa bağlanmalı) |
| Adım sayfası | `packageStepPage` :573, `openPackageStep` :581, `PackagePracticePage`(+State) :614-647 | ~75 | `package_step_page.dart` |
| Seviye kontrol akışı | `PackageCheckFlow` :652, `_CheckStage` :665, `_PackageCheckFlowState` :667-993 | ~340 | `package_check_flow.dart` |
| Seviyeler ve bitiş ekranları, metinler | `PackageLevelsScreen` :998-1201, `checkClosedLine` :1204, `checkWaitingLine` :1210, `nextLevelLine` :1218, `spacedLine` :1231, `starsLine` :1272, `LevelStars` :1281, `PackageCompleteScreen` :1305-1419 | ~420 | `package_levels_screen.dart`, `package_copy.dart` |
| Hero ve başlangıç kartı | `PackageHero` :1424-1592, `_confirmStart` :1595, `PackageStartCard` :1632 | ~250 | `package_hero.dart` |
| Seviye tarayıcı | `_LevelBrowser`(+State) :1677-1865, `_LevelCard` :1868-2003, `_Dots` :2006 | ~360 | `level_browser.dart` |

Not: `_Dots` adı kit.dart:981'de de var. İkisi de private olduğu için çakışmıyor.

Dış kullanım:
- `PackageHero` ve `PackageStartCard`: koro_hub
- `PackageCompleteScreen` ve `packageStepPage`: home_shell
- `mixedChoiceScreen` ve `PackageHistoryTap`: daily_challenge_view

Katman notu: dosya `infrastructure/audio/just_audio_clip_player.dart` ve `click_track.dart`'ı doğrudan import ediyor (:19-20, 6. bölüm).

---

## 3. `lib/trainer/state/trainer_store.dart` (1.729 satır)

### 3.1 Yapı ve üye sayıları

Dosyadaki üst düzey bildirimler:
- `TrainerPersistence` arayüzü :33
- `FileTrainerPersistence` :45
- `MemoryTrainerPersistence` :57
- `NodeProgress` :81, `GateAttempt` :90, `GateEvidence` :104, `ItemStat` :128, `DayActivity` :135
- `dayKey` :149
- **`TrainerStore extends ChangeNotifier` :154-1687 (1.534 satır)**
- `RangeTestRecord` :1691

`TrainerStore` üyeleri (`members.py`; tam liste `trainer_store_members.txt`):

| Tür | Sayı |
|---|---:|
| Alan | **77** (71 örnek alanı ve 6 `static const`; 68 public, 9 private) |
| Getter | **41** (hepsi public) |
| Setter | 1 (`notation`) |
| Metot | **66** (55 public, 11 private; 2'si static) |
| Kurucu | 1 |
| **Toplam üye** | **186** |

- Public değiştirilebilir alan sayısı **49**. Dış kod bunlara doğrudan yazıyor.
- Ad eşleşmesiyle ölçtüm:
  - `store.x = …` biçiminde 27 yazma, 10 dosyada
  - `..x = …` cascade biçiminde 14 yazma, 2 dosyada
  - `answers[...] = …` biçiminde 10 koleksiyon değişikliği, 4 dosyada
- En çok yazan dosyalar: onboarding_flow (9 alan yazımı ve 7 `answers` yazımı), settings_tab (17), home_shell (5).
- Kalıcılık kararı da UI'da: `store.save()` dışarıdan 34 kez çağrılıyor, 15 dosyada.

### 3.2 Sorumluluk kümeleri (satır aralıklarına göre)

| Küme | Satırlar | Alan | Getter | Metot | Toplam |
|---|---|---:|---:|---:|---:|
| Kalıcılık ve yaşam döngüsü (load, save, flush, startFresh, resetAll, encode/decode) | 155-175, 728-860, 1381-1687 | 8 | 1 | 9 (+ kurucu) | 19 |
| Onboarding, profil, hesap, deneme | 176-199 | 9 | 3 | 0 | 12 |
| Tercihler, görünüm, maskot, dil, koyu mod, geçme yüzdesi | 200-253, 393, 643-650 | 15 | 2 | 1 (+ setter) | 19 |
| Ders düğümleri, yıldız, kilit | 254-256, 861-877, 918-1086 | 4 | 4 | 12 | 20 |
| Pro/premium kapısı | 878-917 | 2 | 1 | 3 | 6 |
| Aralıklı tekrar ve bellek | 257-264, 1252-1261 | 2 | 2 | 1 | 5 |
| Hatırlatıcı ve pratik saati | 265-269 | 2 | 0 | 0 | 2 |
| Koro modu, ses partisi, ipucu sayfaları | 276-298 | 5 | 1 | 2 | 8 |
| Ses aralığı testi ve madalya (rozet verisi) | 299-376 | 8 | 2 | 2 | 12 |
| Egzersiz seviyeleri (echo, clap) | 377-392 | 4 | 0 | 0 | 4 |
| Öğrenme paketleri (PKG-01) | 395-642 | 5 | 4 | 8 | 17 |
| Günlük rota, oturum seçimi, "bugün yapıldı" işaretleri | 651-727 | 7 | 8 | 7 | 22 |
| Kapı denemeleri (gate log) | 1087-1121 | 2 | 0 | 2 | 4 |
| Pratik kanıtı, gün, XP, seri, trend, görevler, pilot gözlem | 270-275, 1122-1251, 1262-1281, 1320-1380 | 3 | 10 | 16 | 29 |
| Sessiz gün | 1282-1319 | 1 | 3 | 3 | 7 |

Rozetler store'da tutulmuyor, `badges.dart`'ta türetiliyor (`bestStreakOf`, trainer_store.dart:11). Store yalnız `rangeBestPlace`, `rangeNoteMedal` ve `lastStreakCelebrated` alanlarını saklıyor.

### 3.3 Bağımlılık ve dinleme

- **Doğrudan import edenler:** 28 lib dosyası (23 üretim, 3 vitrin, 2 öğretmen/QA) ve 51 test dosyası.
- **Daha geniş bağımlılık:** import, `TrainerScope` ya da `TrainerStore` adıyla bağlanan toplam **68 lib dosyası**. 39 dosya `TrainerScope.of|read|maybeRead(context).store` kalıbını kullanıyor.
- **Dinleme mekanizması: `ChangeNotifier` ve `InheritedNotifier`.**
  - `TrainerScope extends InheritedNotifier<TrainerStore>` (lib/trainer/app/scope.dart:15-29).
  - `TrainerScope.of` ile bağımlılık kuran **100 çağrı** her `notifyListeners`'ta yeniden kuruluyor. Ayrıca 72 `read` (bağımlılıksız) ve 8 `maybeRead` var.
  - Ek dinleyiciler: `ListenableBuilder(Listenable.merge([store, choirStore]))` (home_shell.dart:179-180), `_store.addListener` (trainer_app.dart:246, :276, :279), `kept_takes_view.dart:128`.
- **Yenileme tanecikli değil.** `save()` önce `notifyListeners()` çağırıyor (trainer_store.dart:744-745). Her cevap ya da ayar değişikliği tüm `TrainerScope.of` kullanıcılarını yeniden kuruyor.
  - Store içinde `notifyListeners()` 7 kez, `save();` 19 kez geçiyor.
  - Yerel UI durumu için lib'de 490 `setState(` var.
- **Katman ihlali.** Store, `trainer/ui/round_streak.dart`'ı yalnız `passPercentChoices` için import ediyor (trainer_store.dart:29). O dosya `material.dart` ve `kit.dart`'ı import ediyor, yani durum katmanı UI kitine bağlanıyor. Ayrıca UI klasörlerindeki saf mantık dosyalarını import ediyor: `home/daily_route.dart` (:27), `koro/range_score.dart` (:28).

### 3.4 Kalıcılık

- **SharedPreferences değil.** Kayıt tek bir JSON belgesi:
  - `FileTrainerPersistence` → `JsonFileStore(getApplicationSupportDirectory, 'ear_trainer')` (trainer_store.dart:45-46).
  - Dosya `…/Application Support/ear_trainer.json`.
  - Yazım atomik: önce `.json.tmp`'ye yazılıyor, sonra yeniden adlandırılıyor (json_file_store.dart:35-43).
- **Okunamayan belge silinmiyor.** `.unreadable.json` olarak kenara konuyor (json_file_store.dart:48-52) ve kullanıcıya kurtarma ekranı açılıyor (trainer/app/store_recovery_screen.dart:32, trainer_app.dart:388, :467).
- SharedPreferences yalnız öğretmen panosunda kullanılıyor (lib/teacher_review/review_storage.dart:12, :25).
- **Kalıcı anahtarlar** (`_encode`, trainer_store.dart:1383-1473): 52 üst düzey anahtar ve `prefs` altında 11 alt anahtar.
  - `version` (hep 1), `onboardingDone`, `setupDone`, `answers`, `dailyMinutes`, `dailyXpGoal`, `accountLabel`, `username`, `trialAcknowledged`, `trialReminderDays`
  - `prefs{notation, transposition, timbre, keyboard, hints, hintsPromptShown, notifications, uiSounds, listenAutoPlay, showMascot, mascotId}`
  - **İlerleme anahtarları:** `nodes` (ders yıldızları), `gateAttempts`, `stats` (öğe başına doğru/deneme), `days` (gün başına soru/doğru/oturum/trainer/mikrofon turu), `xp`, `packages` (PackageLedger), `stepReviews`, `memory` (aralıklı tekrar), `reviewDay`, `melodyEchoLevel`, `rhythmEchoLevel`, `clapLevel`, `rangeScores`, `rangeTests`, `rangeBestPlace`, `rangeNoteMedal`, `koroRange`, `quietDays`
  - Diğerleri: `lastTrainer`, `appMode`, `choirModeId`, `voicePart`, `seenSheets`, `lastStreakCelebrated`, `rangeScoreModel`, `clapLook`, `passPercent`, `package`, `breathDay`, `sessionDay`, `lastRangeDay`, `sessionPick`, `echoLast`, `echoDay`, `voiceDay`, `warmUpDay`, `language`, `darkMode`, `memoryModel`, `practiceMinutes`, `reminderPlan`
- İlerlemenin bir kısmı başka belgelerde. Bu belgeler TrainerStore dışında ve kendi biçimleriyle saklanıyor:
  - `result_history.json`: `FileResultHistory`, 8 MB, `schemaVersion` var (file_result_history.dart:20, :42). Paket defteri buradan da içe aktarılıyor (`importPackageHistory`, trainer_store.dart:608).
  - `choir.json` (8 MB), `ranking.json`, `practice_preferences.json`, `review_pilot_checkpoint.json`, `research_log.json` ve kept-takes index'i.
- **Sürümleme ve göç yok.**
  - `'version': 1` yazılıyor (:1384) ama `_decode` onu hiç okumuyor (grep: tek geçiş :1384).
  - Göç adımı yok. `_decode` hoşgörülü: eksik ya da tipi yanlış her alan sessizce varsayılana dönüyor (:1475 sonrası `get<T>`).
  - İki alt model "sürüm farklıysa at" kuralı uyguluyor:
    - `memoryModel` (`'hlr-lite-2'`, review_memory.dart:12; kontrol trainer_store.dart:1646)
    - `rangeScoreModel` (`'match-1'`, range_score.dart:32; kontrol :1600, :1613)
    
    Bu iki modelin formülü değişirse aralıklı tekrar belleği ve aralık skorları bilinçli olarak sıfırlanıyor.
- **Bütçe sınırı.** `JsonFileStore` varsayılan sınırı 1 MB (json_file_store.dart:9).
  - `days`, `stats` ve `memory` budanmıyor. `days` için temizleme kodu yok (grep).
  - Sınır aşılırsa `write` `FormatException` atıyor, `_flush` bunu yutuyor ("Kept in memory; the next save retries", trainer_store.dart:758-760). Bu sessiz veri kaybı riski.
  - Gerçek belge boyutu cihazlarda **ölçülmedi**.
- **Ufak tutarsızlık.** `resetAll` (:789-859) `trialReminderDays` alanını sıfırlamıyor. Alan dosyada yalnız :199, :1393 ve :1491'de geçiyor.

### 3.5 Refactor sırasında veri kaybı riski

**Yüksek risk.**
- **Anahtarın kendisi sözleşme.** Alan adı ile JSON anahtarı birkaç yerde farklı:
  - `dailyXpGoalOverride` ↔ `'dailyXpGoal'`
  - `seenTrainerSheets` ↔ `'seenSheets'`
  - `packageChoice` ↔ `'package'`
  - `packageLedgers` ↔ `'packages'`
  
  Bir anahtar yeniden adlandırılırsa ya da taşınırsa, eski belge hata vermeden okunur ve o değer sessizce varsayılana döner.
- **İlerleme kimlik string'lerine bağlı.** Ders düğümü kimlikleri (ör. `'pitch-intro'`), öğe kimlikleri (`'m2'`, `'4'`), paket ve adım kimlikleri (learning_package.dart:354-359) belgede anahtar olarak saklanıyor. İçerik dosyaları bölünürken bunlardan biri değişirse ilgili ilerleme yetim kalır.
- **Test kapsamı dar.** Gidiş-dönüş testi (test/trainer/trainer_store_test.dart:103-133) 52 anahtardan yaklaşık 12'sini sınıyor. Eski bir belgenin tamamını sabit olarak okuyan "altın belge" testi yok.

**Öneri (kod değiştirilmedi):** store bölünmeden önce iki adım atılmalı:
1. Gerçekçi tam bir v1 belgesini fixture olarak alıp bütün alanları doğrulayan bir okuma testi eklenmeli.
2. `version` okunmalı ve gerekiyorsa göç adımı eklenmeli.

Bölme, mevcut belge biçimi değişmeden yapılmalı. Her alt store (tercihler, ilerleme, paketler, koro/aralık, günlük rota) aynı belgenin kendi alt anahtarlarını okuyup yazmalı.

---

## 4. İki UI kiti

### 4.1 Neyi dışa açıyorlar, kim kullanıyor

| | `lib/trainer/ui/kit.dart` (yeni) | `lib/features/common/ui/resonia_ui.dart` (eski) |
|---|---|---|
| Satır | 2.448 | 785 |
| Public bileşen | 33 widget, 5 tip/token, 12 fonksiyon; `app_icons.dart` re-export (:12) | 10 widget (`ChunkyButton`, `AnswerOption`, `FeedbackPanel`, `DataLabel`, `StatusPill`, `LessonProgressBar`, `StatTile`, `LessonScaffold`, `LevelPicker`, `EqualHeightGrid`), 3 enum (`ChunkyTone`, `OptionState`, `PillTone`), 1 veri sınıfı (`LevelChoice`) |
| Renk kaynağı | `TC` global paleti (kit.dart:317) | `context.palette` = `Theme.extension<ResoniaPalette>() ?? ResoniaPalette.light` (resonia_theme.dart:449-455). Boşluk için `ResoniaSpacing`/`ResoniaRadius` |
| lib importer | 121 (104 üretim, 14 vitrin, 1 öğretmen panosu, 2 yalnız test) | 23 (**2 üretim**, 21 yalnız test) |
| test importer | 37 | 12 |

İki kitin ortak tabanı `lib/app/theme/resonia_theme.dart` (455 satır). Bu dosyayı 41 üretim dosyası import ediyor; 36'sı yalnız `ResoniaMotion` ve haptik yardımcıları için. Geri kalan 5 dosya: resonia_ui, micro_lesson_screen, rhythm_imitation_screen, transient_alignment ve `ResoniaTheme.light()` sarmalayıcısını kullanan exercise_catalog. kit.dart'ın kendisi de `ResoniaMotion` (10 kullanım) ve `pressHaptic` (1) alıyor.

**resonia_ui'nin üretimdeki iki kullanıcısı:**
- `lib/features/learning/micro_lesson_screen.dart`: `LessonScaffold`, `ChunkyButton` ×2, `StatusPill`. Üretimde yalnız `rhythm_imitation_screen.dart:624`'ten açılıyor.
- `lib/features/rhythm_imitation/rhythm_imitation_screen.dart`: `LevelPicker` ve `LevelChoice` (:284-300).

**İki kiti birden import eden tek üretim dosyası:** canlı ritim ekranı `rhythm_imitation_screen.dart`. Import satırları:
- resonia_theme :7
- resonia_ui :19
- exercise_header :25
- kit :26
- rhythm_track :27

Kit dışından aldıkları: `ResoniaSpacing` ×5, `ResoniaMotion`, `ResoniaHapticsScope` ve `context.resultColors` (:1301).

İki dosya da `StatTile` adında bir sınıf dışa açıyor (kit.dart:2142 ve resonia_ui.dart:465). Ritim ekranı ikisini `show`/`hide` olmadan import ediyor. `StatTile` kullanmadığı için şu an derleniyor, ama kullanırsa belirsizlik hatası çıkar.

**Statik çıkarım (çalışma zamanında doğrulanmadı):** canlı ritim ekranı, nereden açıldığına göre **iki farklı tema altında** çalışıyor.
- **Egzersizler kataloğundan açılınca** ekran `Theme(data: ResoniaTheme.light(), child: screen)` ile sarılıyor (`legacy: true`; lib/trainer/koro/exercise_catalog.dart:110, :214). Eski açık tema ve `ResoniaPalette.light` uzantısı geçerli oluyor. Kit bileşenleri ise global `TC`'yi okuyor. Koyu modda bu, koyu TC token'larıyla açık eski Material temasının karışması demek.
- **Paket dersinden açılınca** sarmalayıcı yok (package_flow.dart:403). Bu durumda `trainerTheme()` (kit.dart:534-635) geçerli. Bu tema hiçbir `ThemeExtension` kaydetmiyor; `extensions:` yalnız resonia_theme.dart:347'de var. Sonuçta `context.palette` ve `context.resultColors` her zaman `ResoniaPalette.light` / `ResoniaResultColors.light` sabitine düşüyor (resonia_theme.dart:449-455, :206-217).
- **`MicroLessonScreen`** yeni bir route ile açıldığı için (rhythm_imitation_screen.dart:622-627) yine trainerTheme altında çalışıyor. Orada `ChunkyButton` birincil tonunda yüz rengi `scheme.primary` (trainer mavisi `0xFF2458BB`), gölgesi `palette.primaryDeep` (eski mor `0xFF3B2BBF`) (resonia_ui.dart:42-47). `ChunkyTone.record` ve `success` tonları eski coral `0xFFE5483A` ile eski mint'i kullanıyor; trainer coral'ı `0xFFD83A55`.

### 4.2 Aynı işi yapan çift bileşenler

| İş | kit.dart | resonia_ui.dart | Not |
|---|---|---|---|
| Birincil düğme | `BigButton` :799 (56 px, mavi dolgu) | `ChunkyButton` :13 (52 pt, `ChunkyTone`) | Üretimde 52 dosya `BigButton` kullanıyor, `ChunkyButton`'ı yalnız micro_lesson |
| İkincil düğme | `SoftButton` :1038, `TextLink` :1022 | `ChunkyButton(tone: neutral)` | |
| İlerleme çubuğu | `ProgressBar` :1303 | `LessonProgressBar` :417 | |
| İstatistik kutusu | `StatTile` :2142 | `StatTile` :465 | **aynı ad** |
| Hap ve etiket | `Tag` :1968, `TiltTag` :1605, `TrainerBadge` :1688, `HeroPill` :1188 (ölü) | `StatusPill` :379 ve `PillTone` | |
| Cevap seçeneği | `ChoiceTile` :1709, `OptionChip` :1626 | `AnswerOption` :153 ve `OptionState` | Üretim egzersizlerinin ikisi de bunları kullanmıyor; kendi `_OptionButton` (quiz_view.dart:1404) ve `_AnswerTile` (listen_choice_screen.dart:911) widget'ları var (7. bölüm) |
| Bölüm etiketi | `SectionHead` :2389 | `DataLabel` :368 (ve `resoniaDataLabel`, resonia_theme.dart:438) | |
| Sayfa iskeleti ve başlık | `TopBar` :1362, `CrumbBar` :1251, `PageTitle` :1286 | `LessonScaffold` :504 | Kit'te tam iskelet yok (7. bölüm) |
| Seviye seçici | `Segmented` :1820, `ChoiceTile` | `LevelPicker` :627 ve `LevelChoice` :618 | |
| Geri bildirim paneli | yok (ekranlar `AppCard` ile kuruyor) | `FeedbackPanel` :274 | |
| Eşit yükseklikli ızgara | yok | `EqualHeightGrid` :746 | |
| Tema ve token | `TC`, `TT`, `TrainerPalette`, `trainerTheme()` | `ResoniaTheme.light/dark` (resonia_theme.dart:260, :282), `ResoniaPalette`, `ResoniaSpacing` :10, `ResoniaRadius` :18 | |

Kullanım sayıları:
- resonia_ui'den üretimde canlı kalanlar: `ChunkyButton`, `ChunkyTone`, `StatusPill`, `LessonScaffold` (ve onun iç `LessonProgressBar`'ı), `LevelPicker`, `LevelChoice`.
- `AnswerOption`, `OptionState`, `FeedbackPanel`, `DataLabel`, `StatTile` ve `EqualHeightGrid`'i yalnız erişilemeyen eski ekranlar kullanıyor.
- Dosya bazında kit kullanım listesi `kits.json`'da. En yoğun kullanan üretim dosyaları (referans / farklı sembol):

| Dosya | Referans | Farklı sembol |
|---|---:|---:|
| home_shell | 167 | 14 |
| stats_tab | 125 | 17 |
| package_flow | 116 | 14 |
| rhythm_imitation_screen | 86 | 6 |
| onboarding_flow | 80 | 11 |
| range_test | 78 | 12 |
| settings_tab | 74 | 12 |

---

## 5. Tema ve tasarım token'ları

### 5.1 ThemeData, ColorScheme, açık/koyu mod

- **Üretimdeki tema** `trainerTheme()` (kit.dart:534-635):
  - Tek `ThemeData(useMaterial3, fontFamily 'Inter')`.
  - `ColorScheme.fromSeed(seedColor: TC.primary, …)` (:539-547).
  - Çağrı yeri `trainer_app.dart:436`. Hemen altında `themeMode: ThemeMode.light` (:437) var; `darkTheme` verilmiyor.
- **Diğer temalar:**
  - Öğretmen panosu kendi `ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: TC.primary))` temasını da kuruyor (teacher_dashboard.dart:368-370).
  - Eski `ResoniaTheme.light()/dark()` (resonia_theme.dart:260-347) eski `ResoniaApp`'te kullanılıyor (resonia_app.dart:138-139; yalnız testlerden erişiliyor). Ama `ResoniaTheme.light()` **üretimde de bir yerde canlı**: Egzersizler kataloğu ritim ekranını onunla sarıyor (exercise_catalog.dart:110, :214; 4.1).
- **Koyu mod Flutter teması üzerinden çalışmıyor.** Akış:
  1. `store.darkMode` alanı değişiyor.
  2. `TC.use(TrainerBrightness.dark)` global statik paleti değiştiriyor (kit.dart:325-327; trainer_app.dart:277-279, :312-315).
  3. Kök ağaç yeniden kuruluyor.
  
  `TC` değiştirilebilir bir global singleton. Renkler `Theme.of(context)` ile değil `TC.x` getter'larıyla okunuyor. kit.dart:319-321 de "token'ı build'den uzun yaşayan alanda saklama" uyarısını yazıyor.
- **Token dosyası:**
  - Ayrı bir dosya yok. Renk token'ları kit.dart içinde: `TrainerPalette` 59 alan (:34-312; `dark` :166, `light` :240), getter'lar `TC` :317-448, tipografi `TT` :673-770.
  - DESIGN.md ön bölümü radius (7 değer) ve spacing (8 değer) token'ları tanımlıyor (DESIGN.md:104-120), ama trainer kodunda radius ve spacing sabiti **yok**.
  - Kodda tek spacing/radius sabiti eski `ResoniaSpacing` ve `ResoniaRadius` (resonia_theme.dart:10-22). Değerleri DESIGN.md ile çelişiyor:

| Token | Eski sabit (resonia_theme.dart) | DESIGN.md |
|---|---:|---:|
| spacing md | 16 | 12 |
| spacing lg | 24 | 16 |
| radius card | 20 | 18 |
| radius button | 16 | 19 (primary) |

### 5.2 Elle yazılmış değerler (yorumlar hariç; `tokens.py`)

| Ölçüt | Yalnız main.dart'tan erişilen (305 dosya) | Tüm lib (436) |
|---|---|---|
| `fontSize:` toplam | 261 | 306 |
| sayısal sabit `fontSize:` | **246** (kit.dart 32, diğer 56 dosya 214) | 290 |
| farklı sayısal değer | **34** | 34 |
| DESIGN.md ölçeği dışındaki kullanım (ölçek 10/12/14/15/16/17/18/22/30) | 125 kullanım, 25 farklı değer | ölçülmedi |
| `BorderRadius.circular(` / `Radius.circular(` | 193 / 27 | 234 / 35 |
| farklı sayısal radius | **26** | 30 |
| DESIGN.md radius token'ı dışındaki kullanım (token'lar 10/14/15/16/18/19/99) | 113 / 199 sayısal kullanım | ölçülmedi |
| `Color(0x…)` | 268 (213 farklı): tema dosyalarında 191, **dışarıda 77 (16 dosya)** | 321: tema dosyalarında 191, dışarıda 130 |
| `EdgeInsets*` kurucusu | **508**, 263 farklı argüman | 706, 318 farklı |

**Kullanıcının sayıları doğrulandı:**
- "247 fontSize": üretim kapsamında 246 sayısal `fontSize:` çıktı.
- "26 radius": üretim kapsamında 26 farklı sayısal radius değeri çıktı.

**fontSize sıklıkları (üretim, sayısal):**
- 12×39, 11×26, 13×25, 10×18, 15×18, 14×16, 12.5×11, 16×10, 11.5×8, 14.5×8
- 30×6, 26×6, 17×6, 20×6, 13.5×5, 22×5, 32×4, 18×3
- 27, 9, 28, 40, 34, 24, 9.5, 64, 56, 19 ikişer kez; 37, 43, 55, 36, 60, 44 birer kez
- Sayısal olmayan 15 ifade de var (ör. `gold ? 46 : 36`).
- En çok elle yazan dosyalar: home_shell 21, choir/app/take_screen 15, assignment_screen 9, rhythm_imitation_screen 9.

**Radius sıklıkları (üretim, sayısal):**
- 16×34, 14×22, 20×20, 10×12, 4×11, 12×11, 22×10, 18×10, 2×8, 24×7, 99×7, 30×7, 3×7, 8×6, 999×5
- 5×4, 6×4, 9×3, 13×3, 28×2; 40, 7, 26, 15, 1.5 ve 4.5 birer kez
- "Hap" biçimi iki farklı değerle yazılmış: 99 ve 999.

**EdgeInsets dağılımı (üretim):**
- Türlere göre: fromLTRB 179, symmetric 142, only 140, all 47.
- En sık: `only(bottom: 10)` ×27, `only(top: 8)` ×12, `all(20)` ×11, `only(bottom: 8)` ×11.
- Alt eylem çubuğunun 12 farklı LTRB boşluğu için 7.3'e bakın.

**Tema dışındaki `Color(0x…)` (üretim):**
- DESIGN.md "Token-Only Rule" (DESIGN.md:299-302) illüstrasyonlara izin veriyor. Bu kapsama girenler (55): maestro_hat 14, audio_reactive_orb 9, particle_intro 9, glass 8, motion 7, clap_stage 4, breath_flow 4.
- **Kural dışı görünenler:**
  - `features/rhythm_imitation/transient_alignment.dart:82-89`: 8 sabitlik ayrı bir palet (sahne `0xFF1C1330`, `off 0xFFFF6259` …)
  - `trainer/koro/range_leaderboard_view.dart:23-25`: madalya renkleri
  - `trainer/quiz/quiz_view.dart:1430`, `:1674`, `:1675`
  - `trainer/learn/dictation_pages.dart:741` (`0xFFFDE3E1`, yanlış işareti; token'da `TC.coralSoft` var) ve `:851`
  - `trainer/koro/voice_waves.dart:343` ve `trainer/koro/particle_flow.dart:391`: aynı `_piano = Color(0xFFB8AECB)` iki ayrı yerde
  - `voice_waves.dart:412`, `range_podium.dart:355`, `choir/app/choir_scope.dart:273`, `exercise_tab_parts.dart:343`
- kit.dart'ın kendisinde de palet dışı sabitler var: `TC.notes` (:441-445) ve `contrastOn` (`0xFF121F3D`).

### 5.3 Mercan/kırmızı: kural ve başka amaçla kullanım

**Kural:** DESIGN.md:295-297 "coral never means anything but wrong/mic". Ama DESIGN.md:253-255 aynı rengi "wrong answer, the microphone, **range and choir accents**" olarak tanımlıyor. **DESIGN.md kendi içinde çelişkili.**

**Ölçüm:** üretim dosyalarında `TC.coral` 37, `TC.coralDeep` 26, `TC.coralSoft` 13 ve `TC.coralShadow` 1 kez geçiyor; toplam 77 doğrudan token referansı. Bunlara `toneAt`, `skillTone`, `_areaTone`, `stageFaces` ve `deckFills` yardımcıları üzerinden dolaylı kullanım ekleniyor. Tanımlar dahil grep 30 dosyada eşleşti. `Colors.red` hiç yok.

**Kurala uygun kullanımlar (yanlış cevap veya mikrofon):**
- quiz_view.dart:740, :1175, :1249, :1426-1436, :1505-1510
- listen_choice_screen.dart:228, :240, :473, :926
- session_end.dart:939-940 ("yanlış" sayacı)
- dictation.dart:445, :682, :693
- dictation_pages.dart:1098
- package_flow.dart:892
- melody_echo.dart:1283 (diyez/bemol sapma)
- pulse_chain.dart:258 (kaçan) ve :274 (dinliyor)
- clap_rhythm.dart:1157 (mikrofon ikonu)
- range_test.dart:1496-1562 (mikrofon ve aralık)
- take_screen.dart:512 (kayıt)
- audio_reactive_orb.dart:285-287

**Başka amaçla kullanımlar:**

| Yer | Kullanım | Anlam |
|---|---|---|
| **Egzersizler sekmesi satır ikonları** `ExerciseRow.entry` (lib/trainer/koro/exercise_tab_parts.dart:373-376) | `skillTone(TrainerKind.interval)` → `(TC.coralSoft, TC.coralDeep)` (kit.dart:502-505); `_areaTone(ExerciseArea.rhythm)` → `(TC.coralSoft, TC.coralDeep)` (exercise_tab_parts.dart:560-561) | **Aralık ve Ritim satırlarının ikon kareleri mercan.** Aynı tabloda Ses alanı yeşil (`TC.greenSoft/TC.green`, :562); DESIGN.md'ye göre yeşil "doğru" demek. Bu satırlar Egzersizler sekmesinde kullanılıyor: koro_hub.dart:78 (`ExerciseRow.entry`) ve choir_exercises_tab.dart:155 |
| exercise_tab_parts.dart:74 | selamlama kartında 150 px `TC.coral` daire | süs |
| exercise_tab_parts.dart:220 | çalışılmış günün noktası `TC.coral` | "çalışıldı" |
| exercise_tab_parts.dart:569-575 | `stageFaces` içinde `TC.coralDeep`, kullanım :258 | süs/kategori. :600 ölü `StageSquare` içinde |
| kit.dart:452-456 | `toneAt(1)` → coral; kullananlar `ToneIcon(tone: 1)` (home_shell.dart:3385, koro etkinlik ikonu) ve seviye kartları (package_flow.dart:1816, `toneAt(i)` ile döngü) | süs döngüsü |
| kit.dart:433 | `deckFills` içinde `coralSoft` | süs |
| kit.dart:1123, :1141 | `HeroCard` orb'ları | süs |
| home_shell.dart:3404-3410 | koro ödevi teslim tarihi hapı | uyarı/son tarih |
| stats_tab.dart:1500 | `path_level_fading` noktası | "seviye soluyor" uyarısı |
| skill_radar.dart:430 | ritim ekseni `coralDeep` | beceri kimliği |
| festivals_screen.dart:184 | eski festival metni | uyarı |
| celebration.dart:257, :260; clap_stage.dart:674, :863; applause_burst.dart:232 | konfeti ve alkış paletleri | süs (illüstrasyon) |
| range_dial.dart:95-185 | aralık kadranı | DESIGN.md:253'e göre serbest, :297'ye göre değil |
| settings_tab.dart:1050 | yıkıcı eylem ikon zemini (`TC.red` ile eşleşince) | silme/tehlike |

Not: `TC.notes[0]` (Do notası, kit.dart:440) da coral, ama DESIGN.md "Note Colours" bölümü (:284) bunu açıkça tanımlıyor.

---

## 6. Durum yönetimi, katmanlar ve paketler

### 6.1 Klasör yapısı

| Klasör | Dosya | Satır | Üretim dosyası | Üretim satırı |
|---|---:|---:|---:|---:|
| trainer/koro | 39 | 17.688 | 26 | 14.520 |
| domain | 96 | 16.646 | 58 | 10.202 |
| features (eski) | 40 | 13.808 | 5 | 3.085 |
| trainer/ui | 28 | 11.420 | 26 | 10.970 |
| trainer/learn | 13 | 10.096 | 13 | 10.096 |
| choir/app | 22 | 9.123 | 22 | 9.123 |
| application | 34 | 7.654 | 19 | 4.635 |
| trainer/domain | 19 | 6.660 | 19 | 6.660 |
| infrastructure | 42 | 5.356 | 32 | 4.272 |
| trainer/home | 5 | 4.694 | 5 | 4.694 |
| choir/online | 9 | 3.352 | 9 | 3.352 |
| trainer/stats | 4 | 3.206 | 4 | 3.206 |
| choir/domain | 13 | 2.878 | 13 | 2.878 |
| trainer/settings | 6 | 2.836 | 6 | 2.836 |
| trainer/quiz | 3 | 2.505 | 3 | 2.505 |
| choir/data | 4 | 2.178 | 4 | 2.178 |
| teacher_review | 7 | 2.174 | 0 | 0 |
| trainer/prepare | 3 | 2.151 | 3 | 2.151 |
| trainer/state | 1 | 1.729 | 1 | 1.729 |
| trainer/onboarding | 1 | 1.548 | 1 | 1.548 |
| trainer/ranking | 6 | 1.325 | 6 | 1.325 |
| app | 9 | 1.111 | 4 | 665 |
| trainer/audio, exam, app, sing, practice, content | 5 / 3 / 4 / 3 / 1 / 1 | 898 / 852 / 786 / 745 / 420 / 135 | 17 toplam | |
| choir/midi, choir/audio | 3 / 5 | 770 / 719 | 8 | 1.489 |
| lib kökü, dev, l10n | 5 / 1 / 1 | 525 / 155 / 12 | 2 | 54 |

Gözlemler:
- **İki paralel mimari var.**
  - Eski katmanlı yapı: `domain/` → `application/` → `infrastructure/`, UI tarafı `features/`.
  - Yeni dikey yapı: `trainer/<özellik>`, `choir/<özellik>`; her biri kendi `domain`/`ui`/`state` klasörüyle.
  - Üretim UI'ının neredeyse tamamı `trainer/` ve `choir/` altında. `features/` altında üretimde 5 dosya kaldı.
- **Saf mantık dosyaları UI klasörlerinde duruyor:**
  - `trainer/home/daily_route.dart` (443 satır; yalnız `lang` ve `trainers` import ediyor)
  - `trainer/koro/range_score.dart` (244)
  - `trainer/koro/melody_echo_levels.dart` (311)

### 6.2 Katman ihlalleri (yalnız üretim dosyaları; `layers.py`)

| Kural | Üretimde | Örnekler |
|---|---|---|
| **UI → infrastructure** (port üzerinden değil, doğrudan) | **41 import, 15 dosya** | `trainer/koro/clap_rhythm.dart:19-21` (just_audio_clip_player, pcm16_wav, plugin_audio_lab_backend); `melody_echo.dart:21-22`; `range_test.dart:15-16`; `dictation.dart:9`; `learn/dictation_pages.dart:13-14`; `learn/package_flow.dart:19-20`; `prepare/mic_check_screen.dart:7-8`; `settings/membership_screen.dart:12-14` (purchase_service); `settings/review_pilot_screen.dart:5`; `choir/app/pulse_screen.dart:10-12`; `features/rhythm_imitation/rhythm_imitation_screen.dart:16-18`. `trainer/app/trainer_app.dart:25-42` (13 import) ve `scope.dart:7-8` bileşim kökü sayılabilir |
| **Durum katmanı → UI** | 3 import | `trainer/state/trainer_store.dart:27` (home/daily_route), `:28` (koro/range_score), **`:29` (ui/round_streak → material ve kit)** |
| application → UI | 1 | `application/research_log.dart:8` → `trainer/home/daily_route.dart` |
| application → infrastructure | 3 | `application/listen_choice_controller.dart:15` (click_track), `premium_entitlement.dart:7` (purchase_service), `research_log.dart:7` (json_file_store) |
| domain → Flutter | 1 | `trainer/domain/kept_takes.dart:1` (`foundation`; `KeptTakeStore with ChangeNotifier`, :162). `lib/domain` ve `choir/domain` Flutter import etmiyor, `dart:ui` de yok |
| domain → UI klasörü | 1 | `trainer/domain/pro_plan.dart:2` → `trainer/koro/melody_echo_levels.dart` (saf mantık, yanlış klasörde) |
| eski `features` ↔ `trainer` çapraz | üretimde 5 + 2 | `trainer/koro/exercise_catalog.dart:6` ve `trainer/learn/package_flow.dart:18` eski klasördeki `rhythm_imitation_screen`'i açıyor. `resonia_ui.dart:7` → `trainer/ui/app_icons.dart` |
| infrastructure → application | 13 import, 10 dosya | Port/adaptör yönünde olduğu için ihlal sayılmadı (ör. `supabase_ranking_backend.dart:3` → `ranking_backend.dart`) |
| application → `flutter/foundation` | 11 dosya | `ChangeNotifier` için; yalnız bilgi |

### 6.3 Paketler (`pubspec.yaml` `dependencies`)

`flutter`, `cupertino_icons`, `record`, `just_audio`, `path_provider`, `audio_session`, `crypto`, `path`, `flutter_local_notifications`, `flutter_timezone`, `timezone`, `permission_handler`, `file_picker`, `share_plus`, `archive`, `open_filex`, `flutter_localizations`, `supabase_flutter`, `qr_flutter`, `mobile_scanner`, `http`, `url_launcher`, `in_app_purchase` (3.3.0, sabit), `purchases_flutter` (RevenueCat gözlemci), `in_app_purchase_platform_interface`, `in_app_purchase_storekit`, `in_app_purchase_android`, `sign_in_with_apple`, `google_sign_in`, `sentry_flutter`, `flutter_tabler_icons`, `shared_preferences`, `web`.

Dev bağımlılıkları: `flutter_test`, `integration_test`, `flutter_lints`, `fake_async`.

**Ürün kodunda (main.dart'tan erişilen) hiç import edilmeyen paketler:**
- `path`: yalnız akor yükleyicileri ve `audio_fixture_loader`.
- `shared_preferences` ve `web`: yalnız öğretmen panosu. Yine de mobil derlemeye de bağımlılık olarak giriyor; `shared_preferences` native eklentisinin mobil pakete bağlanıp bağlanmadığı **ölçülmedi**.
- `cupertino_icons`: `CupertinoIcons.` kullanımı 0.

**Durum yönetimi:**
- Harici bir durum kütüphanesi yok (provider, riverpod, bloc yok).
- Desen: `ChangeNotifier` ve `InheritedNotifier` kapsamları. Örnekler: `TrainerScope`, `ChoirScope` (choir_scope.dart:57), `PremiumScope` (premium_entitlement.dart:154), `OnlineChoirScope`, `AccountConsentScope`, `RankingScope`, `ResoniaHapticsScope`, ayrıca `AppServices extends InheritedWidget` (app/app_services.dart:10).
- Ekran içi durum `setState` ile tutuluyor (lib'de 490 çağrı).
- Ekran başına controller deseni yalnız bazı yerlerde var: `application/*_controller.dart`, `listen_choice_controller`, `melody_session`.

---

## 7. Egzersiz ekranları

Yöntem: statik okuma (grep ve elle okuma) ile `/tmp/astra-arch/sec7_count.py`. Erişilebilirlik bilgisi `/tmp/astra-arch/classes.json` dosyasından alındı. Uygulama çalıştırılmadı, ekran görüntüsü alınmadı, test koşturulmadı. Görsel sonuç ölçülmedi.

### 7.1 Dosyalar ve üretimde erişilebilirlik

Aşağıdaki ekranların hepsi `uretim_main`, yani `lib/main.dart`'tan erişilebilir.

| Tur | Ekran sınıfı (dosya:satır) | Üretimde nereden açılıyor |
|---|---|---|
| Dinleme (paket) | `ListenChoiceScreen` lib/trainer/learn/listen_choice_screen.dart:36 | package_flow.dart:104,153,190,250,292,369,441 |
| Dinleme (ders/tekrar/yerleştirme) | `QuizView` lib/trainer/quiz/quiz_view.dart:29 | lesson_flow.dart:351, review_cards.dart:97, placement_flow.dart:90, session_end.dart:528 |
| Ders çerçevesi (tanıtım + söyleme sayfası) | `LessonFlow` lib/trainer/learn/lesson_flow.dart:31 | home_shell.dart:754,761,930,936 |
| Söyleme kartı (ortak bileşen) | `PitchSingCard` lib/trainer/learn/pitch_sing_card.dart:25 | lesson_flow.dart:906, sing_note_station_screen.dart:187 |
| Söyleme istasyonu (deneme sınavı) | `SingNoteStationScreen` lib/trainer/sing/sing_note_station_screen.dart:22 | mock exam akışı |
| Alkış ritmi (mikrofon) | `ClapRhythmScreen` lib/trainer/koro/clap_rhythm.dart:531 | exercise_catalog.dart:238, home_shell.dart:1022, phrase_lesson_screen.dart:159 |
| Alkış sahnesi (ekran değil, animasyon) | `ClapStage` lib/trainer/koro/clap_stage.dart:125, `showClapStylePicker` :1000 | clap_rhythm.dart:1052, :666; ayrıca clap_gallery.dart (dev vitrini) |
| Ritim tekrarı (dokunma) | `RhythmImitationScreen` lib/features/rhythm_imitation/rhythm_imitation_screen.dart:29 | package_flow.dart:403, exercise_catalog.dart:195 |
| Ezgi tekrarı (söyleme) | `MelodyEchoScreen` lib/trainer/koro/melody_echo.dart:44 | home_shell.dart:1019, package_flow.dart:361, exercise_catalog.dart:184, phrase_lesson_screen.dart:149, duel_screen.dart:95 |
| Ezgi diktesi (koro serbest) | `MelodicDictationScreen` lib/trainer/koro/dictation.dart:117 | exercise_catalog.dart:248 |
| Ritim diktesi (koro serbest) | `RhythmDictationScreen` lib/trainer/koro/dictation.dart:474 | exercise_catalog.dart:258 |
| Ezgi diktesi (paket dersi) | `MelodicDictationPage` lib/trainer/learn/dictation_pages.dart:217 | package_flow.dart (import :35) |
| Ritim diktesi (paket dersi) | `RhythmDictationPage` lib/trainer/learn/dictation_pages.dart:882 | package_flow.dart (import :35) |

Dikkat edilmesi gereken iki paralel uygulama var:
- **İki dinleme motoru.** `QuizView` ders, tekrar ve yerleştirme akışında çalışıyor. `ListenChoiceScreen` paket akışında çalışıyor. İkisinde başlık, ilerleme ve cevap kutucuğu farklı kurulmuş.
- **İki dikte ailesi.** `koro/dictation.dart` serbest çalışmada, `learn/dictation_pages.dart` paket dersinde kullanılıyor. İkisi aynı `melodic_dictation` domain'ini paylaşıyor, ama UI ve oynatma kodu ayrı yazılmış.

Eski `features/*` ekranlarının çoğu (interval, pitch_comparison, single_tone_session, melody_session vb.) yalnız testlerden erişiliyor (`a_yalniz_test`). Bu tabloya alınmadı.

### 7.2 Başlık, oynatma, ilerleme ve ana eylem: kim neyi nasıl kuruyor

Bileşenlerin geldiği yer: **K** = lib/trainer/ui/kit.dart, **EH** = lib/trainer/ui/exercise_header.dart (K'yi kullanır), **R** = lib/features/common/ui/resonia_ui.dart, **Y** = dosyanın kendi private widget'ı, **M** = çıplak Material.

| Ekran | Başlık | Oynat/dinle | İlerleme | Ana eylem (alt çubuk) |
|---|---|---|---|---|
| ListenChoiceScreen | K `TopBar(title, progress, counter)` :162-166 | `ListenDisc` (lib/trainer/quiz/listen_disc.dart:20) :432-444 | TopBar içinde K `ProgressBar` ve "i/n" :164-165 | K `BigButton` "Sonraki/Sonucu gör" :531-537, çubuk :197-200 (20,0,20,4). Sonuç ekranında K `BigButton` "Devam et/Bitti" :634 ve K `SoftButton` "Bir tur daha" :641 |
| QuizView | **Y** `_header()` :456-500: K `BackSquare(Ic.x)` :460, `Text(trCaps, TT.crumb)` :466-471, `StreakChip` :476-483 | `ListenDisc` :509-521, find modunda :942 | **Y** `_EvidenceStrip` (:1222, soru başına bir segment) :486-491 ve "i / n" metni :494-497 | K `BigButton` "Sonraki soru/Devam" :1204-1210, "quiz_find_submit" :1032-1037 (20,8,20,20), Evet/Hayır BigButton'ları :779, :803 |
| LessonFlow (tanıtım ve söyleme sayfası) | **Y** satır içi `Row`: K `BackSquare` :477-482 ve `Text(trCaps(kind.title), TT.crumb)` :483-490 | çerçevede yok. Söyleme sayfası PitchSingCard | yalnız tanıtımda K `PageDots` :589. Söyleme sayfasında ilerleme yok | K `BigButton` "lesson_next" :503-509 (24,4,24,16) |
| PitchSingCard | kartın içinde K `AppCard` :212, mikrofon ikonu, "İsteğe bağlı ses kontrolü" ve K `Tag('PUANSIZ')` :216-244 | oynat ile ana eylem birleşik: **Y** `SingRing` (:335), `InkWell` :504-515, eylem `SingRingAction.forState` :617-655 ("Ortamı ölç", "Dinle ve söyle", "Durdur") | `SingRing` içinde 4 adımlık halka (:359-369) | ayrı çubuk yok. "Kaydını dinle" **M** `OutlinedButton.icon` :285-290 (kit dışı) |
| SingNoteStationScreen | EH `ExerciseHeader(title, category, chips:[Puansız])` :151-156, ilerleme yok | PitchSingCard :187 | yok | PitchSingCard içinde |
| ClapRhythmScreen | EH `ExerciseHeader` :939-993: kategori, bilgi sayfası :944-962, çipler (Seviye/Türk-Batı/Taslak/seri) :963-992 | K `BigButton` "Dinle ve başla" (Ic.volume2) :1314-1319, K `TextLink` "Bir kez daha dinle" :1332-1336 | EH ilerleme (seviye merdiveni) :942-943, "Seviye x/y" çipi :964-969, **Y** `_PhaseStrip` :1005 (sınıf :1777), **Y** `_CountPips` :1895 | K `BigButton` "Bitirdim" :1326-1331 vb. (`_buttons` :1310-1386), çubuk :1192-1195 (24,0,24,16) |
| RhythmImitationScreen | EH `ExerciseHeader` :217-276 ve **R** `LevelPicker`/`LevelChoice` :284-300 | K `BigButton` "rhythm_listen" (Ic.volume2, "Dinle (0/n)") :484-497 | EH ilerleme :220, "Seviye" çipi :244-250 | K `BigButton` "Bitirdim" :477-482, aktif çubuk :469-470 (20,0,20,14). Sonuç çubuğu :411-412 (20,4,20,14): step_done :419, next_level :441, apply_next :453, retry :459 |
| MelodyEchoScreen | EH `ExerciseHeader` :690-740 | K `BigButton` "echo_start" "Dinle ve başla" :1135-1140 | EH ilerleme :693, "SEVİYE" çipi :718-724, cevap süresi için K `ProgressBar(height:10)` :796-805 | K `BigButton` "Bitirdim" :1046-1051 (`_buttons` :1039), çubuk :833-844 (24,0,24,16, ekranın en fazla %42'si, kaydırılabilir) |
| MelodicDictationScreen (koro) | K `TopBar(title)` :274, ilerleme/sayaç yok | K `TextLink` "Ezgiyi dinle" :385-389 / :405-409 | K `Tag('SEVİYE x/y · n NOTA')` :280-287 | K `BigButton` "Kontrol et" :360-366 / "Yeni ezgi" :368-373, çubuk :357 (24,8,24,12) |
| RhythmDictationScreen (koro) | K `TopBar(title)` :622 | `ListenDisc(discSize:112)` :642-651 | K `Tag('SEVİYE … · SERİ')` :627-633 | K `BigButton` "Sonraki ritim" :769-774, çubuk :763 (24,8,24,12, yüksekliği 56 olarak önceden ayrılmış) |
| MelodicDictationPage (paket) | K `TopBar(title, progress, counter)` :367-373 | K `BigButton` "Ezgiyi dinle · n hak" (Ic.play) :596-609 | TopBar ilerleme ve "i/n" | K `SoftButton` "Kontrol et" :612-618, K `BigButton` "Sonraki ezgi/Sonucu gör" :620-627, çubuk :383 (20,8,20,12). Sonuç **Y** `_RoundResult` :134-215 |
| RhythmDictationPage (paket) | K `TopBar(title, progress, counter)` :995-1001 | K `BigButton` "Dinle" (Ic.play) :1067-1073, **kaydırma alanının içinde** | TopBar ilerleme ve "i/n" | K `SoftButton` "Kontrol et" :1162-1167, K `BigButton` "Sonraki/Sonucu gör" :1030-1037, çubuk :1028 (20,8,20,12) |

Bu tablodan çıkan gözlemler:
- **Oynat düğmesi beş farklı biçimde kurulmuş.**
  - `ListenDisc`: ListenChoice, Quiz, koro ritim diktesi.
  - `BigButton(Ic.play)`: paket diktelerinin ikisi.
  - `BigButton(Ic.volume2)` "Dinle ve başla": alkış, ezgi tekrarı, ritim tekrarı.
  - `TextLink`: koro ezgi diktesi.
  - Halkaya gömülü InkWell: söyleme kartı.
- **Aynı türde dört ilerleme dili var.**
  - TopBar içinde ProgressBar ve sayaç: ListenChoice ve paket dikteleri.
  - ExerciseHeader içinde seviye ilerlemesi ve "Seviye" çipi: alkış, ezgi tekrarı, ritim tekrarı.
  - `_EvidenceStrip` ve sayaç: QuizView.
  - Yalnız `Tag` etiketi, çubuk yok: koro dikteleri.
- **Seviye etiketinin yazımı tutarsız.** melody_echo.dart:720'de "SEVİYE …" büyük harfle. clap_rhythm.dart:966 ve rhythm_imitation_screen.dart:248'de "Seviye …" ExerciseChip olarak. koro dictation.dart:284 ve :632'de "SEVİYE" ama `Tag` bileşeniyle.
- **İki kitten birden import eden tek egzersiz ekranı `rhythm_imitation_screen.dart`.** R'yi :19'da, K'yi :26'da, EH'yi :25'te import ediyor. R'den yalnız `LevelPicker`/`LevelChoice` kullanıyor (:284-300). Ayrıca `resonia_theme.dart`'tan `ResoniaSpacing.sm/xs` alıyor. Diğer trainer ekranları resonia_theme'den yalnız `ResoniaMotion` alıyor.

### 7.3 Ortak bir egzersiz iskeleti var mı?

Üretimde tam bir egzersiz iskeleti **yok**. Yalnız başlık katmanı kısmen ortak.

- **`ExerciseHeader`** (lib/trainer/ui/exercise_header.dart:12): geri düğmesi, kategori ile başlık, bilgi düğmesi, ilerleme ve çip satırı. Üretimde 9 dosya kullanıyor: rhythm_imitation_screen, clap_rhythm, melody_echo, sing_note_station_screen, warm_up_screen, breath_screen, choir/app/guided_block_screen, choir_routine_screen, pulse_screen. Gövdeyi ve alt eylem çubuğunu kapsamıyor.
- **K `TopBar`** (kit.dart:1362-1431): ListenChoice, iki paket diktesi, iki koro diktesi, package_flow, phrase_lesson, range_test, voice_count, mic_check ve mock_exam kullanıyor. O da yalnız başlık.
- **R `LessonScaffold`** (resonia_ui.dart:504-615): üst kısım, alt kısım, ilerleme ve sayaçla tam bir iskelet. Ancak üretimde yalnız `MicroLessonScreen` (lib/features/learning/micro_lesson_screen.dart:15) kullanıyor. Diğer 11 kullanıcısının hepsi yalnız testlerden erişilen eski `features/*` ekranları. Ayrıca eski tema API'sine bağlı (`context.palette`, `ResoniaSpacing`).
- **Elle kurulan başlık:** lesson_flow.dart:474-492 ve quiz_view.dart:456-500. İkisi de K `CrumbBar`/`TopBar`'ın yaptığını yeniden yazıyor.
- **Gövde ve alt çubuk her ekranda elle kurulmuş.**
  - `Scaffold(backgroundColor: TC.canvas, body: SafeArea(child: Column(` kalıbı üretim kodunda **36 kez, 30 dosyada** geçiyor. Üretimde Scaffold içeren 48 dosya ve toplam 59 `Scaffold(` var (sec7_count.py).
  - Kaydırma sarmalayıcısı ekrandan ekrana değişiyor:
    - `ShrinkOrScroll` (listen_choice:184)
    - `FitOrScroll` (clap:997, echo:742)
    - `SingleChildScrollView` (koro dikte :276/:624, paket dikte :375/:1003, ritim tekrarı :277)
    - `ListView` (söyleme istasyonu :158, lesson_flow sayfaları)
    - `AnimatedSwitcher` (lesson_flow, quiz)
  - Alt eylem çubuğu üretimde **17 yerde** (sec7_count.py 16 yer buldu, ritim tekrarı ikinci çubuğu elle eklendi) ve **12 farklı** `EdgeInsets.fromLTRB` değeriyle kurulmuş (sec7_count.py 10 değer buldu, ritim tekrarının iki çubuğu elle eklendi): (20,0,20,4), (20,0,20,12), (20,0,20,14), (20,0,20,16), (20,4,20,14), (20,8,20,12), (20,8,20,20), (24,0,24,16), (24,4,24,16), (24,8,24,12), (16,4,16,16), (16,8,16,16). Not: (20,0,20,16) mock_exam'da iki kez geçiyor.
- **Cevap kutucuğu için üç ayrı uygulama var:**
  - R `AnswerOption` (resonia_ui.dart:153-270): yalnız eski interval, pitch_comparison ve guest_onboarding ekranları kullanıyor.
  - Y `_OptionButton` (quiz_view.dart:1404).
  - Y `_AnswerTile` (listen_choice_screen.dart:911).
  
  Dikte seçenekleri bunların hiçbirini kullanmıyor, `AppCard` kullanıyor (koro dictation.dart:684, paket dictation_pages.dart:1120).
- **Sığdırma/kaydırma için iki yardımcı var:** K `FitOrScroll` (kit.dart:785) ve lib/trainer/ui/shrink_or_scroll.dart `ShrinkOrScroll`.

### 7.4 Kopya kod örnekleri

1. **Tur sonu kartı.** lib/trainer/learn/listen_choice_screen.dart:551-650 ile lib/trainer/learn/dictation_pages.dart:134-215 (`_RoundResult`). Aynı yapı:
   - `AppCard(color: clean ? TC.greenSoft : TC.card)` ve `TT.h2` başlık
   - "Temiz tur: ölçüt karşılandı." / "Bu turda ölçüte ulaşmadın…" metinleri (listen :571-581, pages :167-178)
   - "Sonuç cihaza kaydedilemedi; bu tur ilerlemeye sayılmadı." uyarısı (listen :601, pages :190)
   - `BigButton` "Devam et/Bitti" ve `SoftButton` "Bir tur daha" (listen :634-645, pages :198-207)
   
   `_RoundResult` zaten ayrılmış ama private. ListenChoice onu kullanmıyor.
2. **Dikte nota kutuları.** lib/trainer/koro/dictation.dart:414-470 `_Slots` ile lib/trainer/learn/dictation_pages.dart:698-795 `_Slots`. Ortak olanlar: `Wrap(center, spacing 6, runSpacing 6)`, `Key('dictation_slot_$i')`, `BorderRadius.circular(10)`, `HeldRoom` ile doğru notanın satırı. Farklı olanlar:
   - doğru/yanlış renkleri: koroda `TC.limeSoft`/`TC.coralSoft`, pakette `TC.greenSoft` ve sabit `Color(0xFFFDE3E1)`
   - kutu genişliği: 46'ya karşı 48
3. **Oynatma ve yaşam döngüsü korumasi.** lib/trainer/koro/dictation.dart'ta iki kez satır içinde yazılmış: ezgi :137-225, ritim :500-575. İçerik: revizyon sayacı, `didChangeAppLifecycleState`, `_listenFailed`, "Dinleme tamamlanmadı. Yeniden dinleyebilirsin." metni (:336 ve :657). Aynı mantık dictation_pages.dart:38-108'de `_DictationPlayback` mixin'i olarak ayrılmış, ama private olduğu için koro dikteleri kullanamıyor.
4. **ExerciseHeader yapılandırma bloğu.** clap_rhythm.dart:939-993, melody_echo.dart:690-740 ve rhythm_imitation_screen.dart:217-276'da aynı kalıp tekrar ediyor:
   - `progress: (level+1)/n`, `progressColor: TC.koro`
   - `showExerciseInfoSheet(title: 'Bu egzersiz hakkında')`: clap :946, echo :697, rhythm :224, warm_up :352
   - "Taslak içerik: … eğitimci onayı bekliyor" paragrafı
   - "Seviye x/y" ve `warn: true` "Taslak" çipleri
   - `PopIn(StreakChip(percent: ratioPercent(...)))`: clap :985-992, echo :732-739
5. **Başlık satırı ve yuvarlak düğme.** lesson_flow.dart:474-492 ve quiz_view.dart:456-473, `Row(BackSquare(Ic.x), Expanded(Text(trCaps(..), maxLines:1, ellipsis, TT.crumb)))` satırını elle kuruyor. Bu, kit `CrumbBar` (kit.dart:1251-1283) ve `TopBar` (kit.dart:1362-1431) ile aynı. Ayrıca `_InfoButton` (exercise_header.dart:142-171), `BackSquare`'in (kit.dart:1212-1247) birebir görsel kopyası: 48'lik kutu, 42'lik daire, `TC.card` dolgu, `TC.line` kenar, 48'lik `IconButton`.
6. **Ek: aynı etiketli eylem düğmeleri.**
   - "Bitirdim" + `Ic.check`: clap_rhythm.dart:1326-1331, melody_echo.dart:1046-1051, rhythm_imitation_screen.dart:477-482
   - "Dinle ve başla": clap :1314-1319, echo :1135-1140
   - "Tekrar dinle ve alkışla/söyle/dene" üç farklı varyantla: clap :1366, echo :1166/:1214, rhythm :459-466

### 7.5 İskelet önerisi (kod değiştirilmedi)

Bu bir öneri; davranış değişikliği gerektirmeyen çıkarımlar önce:

1. **`ExerciseFrame`** (lib/trainer/ui/exercise_frame.dart): `Scaffold(TC.canvas) > SafeArea > Column[header, Expanded(body), ExerciseActionBar]`. Parametreler `header`, `body`, `actions`, `scroll: fit|shrink|plain`. 30 dosyada tekrar eden kalıbı ve 12 farklı alt çubuk boşluğunu tek yere toplar. `LessonScaffold`'un (resonia_ui.dart:504) üst/alt mantığı buraya K temasıyla taşınabilir. O zaman `MicroLessonScreen` da bunu kullanır ve resonia_ui'den bir bağımlılık kalkar.
2. **`ExerciseActionBar`**: `BigButton` ile isteğe bağlı `SoftButton`/`TextLink`, sabit yükseklik ayrımı (`SizedBox(height:56)` ve `HeldRoom` kalıbı: dictation.dart:763-776, listen_choice :527-538, dictation_pages :628-637).
3. **Başlık tekleştirme**: `ExerciseHeader` ile `TopBar` ve `CrumbBar` tek bileşen olabilir. Gerekirse `progress`, `counter` ve `chips` için varyantlar eklenir. lesson_flow:474 ve quiz_view:456 buna geçebilir. `_EvidenceStrip` özel ilerleme olarak `progressWidget` yuvasına girer.
4. **`ExerciseInfoButton` ve `BackSquare`**: tek bir `CircleIconButton` (kit). `_InfoButton` kopyası kalkar.
5. **`RoundResultCard`** (public): `_RoundResult`'u (dictation_pages.dart:134) dışa aç. ListenChoice :551-650 bunu kullansın.
6. **`DictationSlots` ve `DictationPlayback` mixin'i** public olsun. Koro ve paket dikteleri aynı kutuyu ve oynatma korumasını paylaşsın. Renk farkı (lime/coral ile green/0xFFFDE3E1) DESIGN.md'ye göre kararlaştırılmalı; burada ölçülmedi.
7. **`PlayControl`**: dört oynatma biçimi (ListenDisc, BigButton play/volume2, TextLink) için ürün kararı gerekir. Teknik olarak `ListenDisc` zaten `label` ve `discSize` alıyor (listen_disc.dart:48,52), yani ortak aday o.
8. **Önerilmeyenler:** `QuizView` ile `ListenChoiceScreen` motorlarını ve koro/paket dikte ailelerini birleştirmek davranış ve kayıt (ResultHistory) farkı taşıyor. Ayrı inceleme ister, toplu birleştirme önerilmiyor.

Ölçülmeyenler: çalışma zamanı görünümü, erişilebilirlik (semantics) eşdeğerliği, testlerin bu ekranları ne kadar kapsadığı.

---

## 8. Yerelleştirme

Betikler: `/tmp/astra-arch/l10n.py`, `/tmp/astra-arch/l10n_outside.py`. Repodaki `tool/extract_strings.dart` aracını, repoya dokunmadan `/tmp/astra-arch/xs/` altındaki kopyasıyla çalıştırdım (lib bir symlink ile bağlıydı).

### 8.1 Mekanizma: ARB yok, kod içinde TR/EN çiftleri var

- **ARB veya gen-l10n yok.** Kökte `l10n.yaml` yok, `AppLocalizations` hiç kullanılmıyor. `MaterialApp` yalnız `GlobalMaterialLocalizations.delegates` kullanıyor (`lib/trainer/app/trainer_app.dart:441-447`).
- **Ana desen `tr(turkish, english)`.** Tanımı `lib/domain/lang.dart:61-62`. Dil, global ve değiştirilebilir `static bool Lang.en` alanında tutuluyor (`lang.dart:11`). Bu alanı `Lang.use(code)` ayarlıyor; çağrı yerleri `trainer_app.dart:302` (Ayarlar'dan dil değişince) ve `trainer_app.dart:446` (`localeResolutionCallback`). Domain katmanı dili `BuildContext` olmadan okuyor; bu global durum testlerde elle ayarlanıyor.
- **Koro modülünde ikinci mekanizma var: `CT._(tr, en)`.** `lib/choir/app/choir_text.dart:20-34`, 1330 satır, 602 literal çağrı. Dili `CT.of(context)` ile `Localizations.localeOf` üzerinden alıyor (`choir_text.dart:28-31`), yani `Lang` globalinden ayrı bir yol.
- **Üçüncü dil katalogu var ama boş.** `const translationCatalogs = <String, Map<String,String>>{};` (`lib/l10n/catalogs.dart:12`). Anahtar İngilizce kaynak metnin kendisi. Kayıtlı anahtar sayısı 0, uygulamayla gelen üçüncü dil yok. `Lang.supported` → `['en','tr']`.
- **Anahtar yok, satır içi çift sayısı var.** `tool/extract_strings.dart` çıktısı: **2620 tekil literal çift (3211 çağrı)**, ayrıca **559 interpolasyonlu** çağrı ve **89 düz literal olmayan** çağrı (ör. `tr(_title, _titleEn)`). İnterpolasyonlu çiftler katalogla çevrilemez; aracın kendi yorumu da öyle diyor (`catalogs.dart:6-7`).
- **`tool/extract_strings.dart` ne yapıyor:** lib altında `(tr|_)\(` çağrılarını regex ile tarıyor. Literal çiftleri sayıyor; `--write` verilirse çevirmen için JSON şablon yazıyor. Varsayılan modu salt okunur (`tool/extract_strings.dart:5-13, 64`).

Kendi sayımım, yorumlar hariç:

| Kapsam | `tr(` çağrısı | `CT._('…')` çağrısı |
|---|---|---|
| Tüm lib | 3259 | 602 |
| Yalnız main.dart'tan erişilen | 2867 | 602 |

### 8.2 TR ile EN'in yan yana yazıldığı diğer desenler

`tr()` dışında beş desen buldum. Bunların bir kısmı çıkarma aracının göremediği yerlerde:

1. **Adlandırılmış alan çiftleri `xxxTr:` / `xxxEn:`:** 77/77 tane.
   - `lib/choir/domain/guided_blocks.dart` 64, `lib/trainer/prepare/warm_up_screen.dart` 6, `lib/choir/data/festival_seed.dart` 5, `mascot_characters.dart` 1, `festival.dart` 1.
   - Seçim ayrı yerde yapılıyor: `text.en ? f.summaryEn : f.summaryTr` (`lib/choir/app/festivals_screen.dart:137`).
2. **Konumsal kurucu çiftleri:** `EchoLevel('Üç ses, adım adım', 'Three notes, step by step', …)` / `EchoMelody(…, 'Çıkış', 'Rising')`.
   - `lib/trainer/koro/melody_echo_levels.dart`: 14 seviye, 82 `EchoMelody(`. Seçim `tr(_title, _titleEn)` ile (`melody_echo_levels.dart:21`).
   - `IntervalType(...)`: 13 tane, `lib/trainer/domain/music.dart:213-330`.
   - Araç bunları "not plain literal" sayıyor ve kataloğa çıkarmıyor.
3. **Boru ayraçlı tek string `'Çıkış ve iniş|Rising and falling'`:** `lib/trainer/domain/phrase_lessons.dart:82…`. Ayrıştırma `_pick` ile yapılıyor (`phrase_lessons.dart:46-49`). Araç bunları görmüyor.
4. **Üçlü ifade (ternary):** gerçek metin için hiç yok. Bulunan 2 tane dil kodu üretiyor: `onboarding_flow.dart:849` ve `maestro_hat.dart:59`'daki `'tr-TR'`.
5. **Yalnız Türkçe metin (EN karşılığı yok):** eski `lib/features/*` ekranları, `lib/domain/learning/skill_graph.dart:249…`, `lib/domain/perception/interval_identification.dart:38-46` ve öğretmen panosu. Öğretmen panosu bilinçli olarak `Lang.use('tr')` kullanıyor (`main_teacher_dashboard.dart:22`).

### 8.3 Türkçe karakter içeren string literal sayısı

Kapsam ve kurallar:
- Yalnız ç ğ ı ö ş ü Ç Ğ İ Ö Ş Ü harflerinden birini içeren literaller sayıldı, yorumlar hariç.
- Türkçe olup bu harfleri içermeyen metinler (ör. `'Koro'`) sayılmadı. Gerçek Türkçe metin sayısı bunun **üstündedir**.
- Katalog dosyaları: `lib/l10n/catalogs.dart`, `lib/choir/app/choir_text.dart`, `lib/domain/lang.dart`.

| Kapsam | Türkçe karakterli literal | Dosya |
|---|---|---|
| Tüm lib | **4126** | 161 |
| lib, katalog dosyaları hariç | **3647** | 159 |
| Yalnız main.dart'tan erişilen (`uretim_main`) | **3188** | 108 |
| `uretim_main`, katalog hariç | **2709** | 106 |

**`tr()`/`_()` çiftinin ilk argümanı olmayan Türkçe literaller** (yani başka desende ya da çevirisiz duranlar): toplam **1010** (73 dosya).

| Sınıf | Literal |
|---|---|
| yalnız testlerin eriştiği (`a_yalniz_test`) | 539 |
| `uretim_main` | 386 |
| diğer `main_*` | 39 |
| kimsenin import etmediği (`b_hic_kimse`) | 28 |
| `dev_vitrin` | 18 |

`uretim_main` içindeki 386'nın çoğu 8.2'deki desenlerden geliyor; çevirisiz metin değiller. Gerçekten yalnız Türkçe olan üretim örnekleri:
- `skill_graph.dart:249` (27 literal)
- `membership_screen.dart:330-334` (17 literal)
- Ay adı tabloları

Dosya bazında ilk 15 (Türkçe karakterli literal):

| # | Dosya | Sayı |
|---|---|---|
| 1 | lib/choir/app/choir_text.dart | 477 |
| 2 | lib/trainer/domain/learning_package.dart | 197 |
| 3 | lib/trainer/learn/package_flow.dart | 121 |
| 4 | lib/trainer/home/home_shell.dart | 120 |
| 5 | lib/trainer/domain/curriculum.dart | 119 |
| 6 | lib/trainer/settings/settings_tab.dart | 89 |
| 7 | lib/trainer/domain/music.dart | 83 |
| 8 | lib/trainer/koro/range_test.dart | 73 |
| 9 | lib/trainer/koro/melody_echo_levels.dart | 72 |
| 10 | lib/features/audio_lab/audio_lab_screen.dart (yalnız test) | 71 |
| 11 | lib/features/rhythm_imitation/rhythm_imitation_screen.dart | 70 |
| 12 | lib/trainer/stats/stats_tab.dart | 70 |
| 13 | lib/trainer/settings/membership_screen.dart | 64 |
| 14 | lib/trainer/learn/lesson_flow.dart | 63 |
| 15 | lib/choir/domain/guided_blocks.dart | 62 |

`tr(` çağrısında ilk sıralar: learning_package.dart 227, home_shell.dart 138, package_flow.dart 133, curriculum.dart 119, settings_tab.dart 112, rhythm_imitation_screen.dart 96.

**Elle kopyalanmış yerel metin tabloları:**
- **Türkçe ay adları 6 kopya:**
  - `lib/trainer/home/home_shell.dart:3262`
  - `lib/trainer/stats/streak_screen.dart:279`
  - `lib/trainer/koro/exercise_tab_parts.dart:18`
  - `lib/trainer/koro/kept_takes_view.dart:17` (kısa ad)
  - `lib/trainer/koro/range_leaderboard_view.dart:141` (kısa ad)
  - `lib/trainer/koro/exercise_designs/d08_week.dart:19` (dev vitrin)
- **Türkçe büyük harf (İ/ı) dönüşümü 3 kopya:** `choir_text.dart:40`, `lib/trainer/koro/koro_hub.dart:59`, `lib/trainer/ui/kit.dart:776`.

### 8.4 Aralık adları: tek kaynak değil, üç ayrı tablo var

**A) Serbest çalışma ve TrainerKind dersleri tek tablodan türüyor: `Intervals.all`.**
- Tablo: `lib/trainer/domain/music.dart:213-330`. `id` alanı kısaltmanın kendisi (`'m2'` :216, `'M3'` :246, `'P5'` :276). Tam ad `_name`/`_nameEn` alanında (`'Küçük 2\'li'` :218 / `'Minor 2nd'`, `'Büyük 3\'lü'` :248 / `'Major 3rd'`).
- Etiket fonksiyonu: `itemLabel` (`lib/trainer/domain/trainers.dart:289`). Satır 301: `TrainerKind.interval => long ? Intervals.byId(id).name : id`.
- **Serbest çalışma:** `lib/trainer/practice/practice_setup.dart:144-151` `itemLabel(...)` çağrısını `long` vermeden yapıyor, kısaltma çıkıyor. Quiz cevap düğmeleri de `_label`'ı `long` olmadan alıyor (`lib/trainer/quiz/quiz_view.dart:368-377`, `:577`). Sonuç: "m2", "M3".
- **TrainerKind dersi:** `lib/trainer/learn/lesson_flow.dart:218-220`'de `_label({bool long = true})` var, tam ad çıkıyor. Yardım başlığı ikisini birleştiriyor: "m2 · Küçük 2'li" (`quiz_view.dart:671-676`).

**B) Seviye ve paket dersleri ayrı bir tablo kullanıyor: `_stepLabel(StepSize)`.**
- `lib/trainer/learn/package_flow.dart:496-509`, örn. `StepSize.majorThird => tr("Büyük 3'lü", 'Major third')` (:500). Kullanıldığı yerler :214, :431, :531.
- Enum ve yarım ses sayısı da ayrı: `lib/domain/perception/step_size.dart:23-52`. `IntervalType.semitones` (`music.dart:179`) ile aynı bilgi.
- A ile farklar: İngilizce `'Major third'` / `'Major 3rd'`; 1 ve 2 yarım ses B'de `'Yarım ses'`/`'Tam ses'`, A'da `'Küçük 2\'li'`/`'Büyük 2\'li'`; 6 yarım ses B'de `'Triton'`, A'da `'Artık 4\'lü'`.

**C) Üçüncü tablo yalnız eski ekranda:** `SolfegeDegree.intervalName`, `lib/domain/perception/interval_identification.dart:38-46`. Küçük harfli, yalnız Türkçe: `"büyük 3'lü"`. Kullanan tek yer yalnız testlerin eriştiği `lib/features/interval/interval_screen.dart:244, 257-258, 444-447`.

Ayrıca `curriculum.dart:375-426`, kısaltma id'leriyle (`'M2'`, `'m2'`…) üçüncü bir açıklama listesi tutuyor. Bu liste ad üretmiyor, `Intervals` id'lerine bağlı.

**Sonuç:** kısaltma ile tam ad arasındaki fark bir `long` bayrağından geliyor ve A tablosunda tek kaynakta. Paket derslerinin adları (B) ise elle yazılmış ikinci bir tablo. Bu yüzden İngilizce ve Türkçe adlandırmada tutarsızlık var.

## 9. Ürün olayları/analitik

### 9.1 Olay sözleşmesi ve hedef

- **Sözleşme:** `lib/domain/analytics/product_event.dart`.
  - 16 olay adı (`:8-28`); olay başına izinli anahtar ve doğrulayıcı (`:31-65`).
  - Zaman damgası dakika hassasiyetinde; kodda "D1/D7/D30 ve funnel için yeterli" diye yorum var (`:120-127`).
  - `sessionId` her açılışta yeniden üretilen rastgele hex; açık şekilde "cihaz veya kullanıcı kimliği değil" yazıyor (`:98`).
- **Ağ hedefi yok.** `ProductEventSink`'in tek gerçek uygulaması bellekteki `InMemoryEventLog` (`:144-163`), ve lib'de kimse kullanmıyor.
- **Uygulamanın kullandığı hedef: `ResearchLog`.**
  - Konum: `lib/application/research_log.dart:42-151`.
  - **İzinle açılıyor, varsayılan kapalı** (`_consent=false`, `:69`; `record` izin yoksa dönüyor, `:136`).
  - İzin verilince cihazda `getApplicationSupportDirectory/research_log` JSON dosyasına yazıyor: en çok 1 MB, 2000 olay (`:17-22, :53`).
  - Rastgele bir `researchId` tutuyor, ama bu kod olaylara eklenmiyor (`:72-74, :126`).
  - **Gönderim yok.** Ayarlar'daki sayfada yalnız aç/kapa var (`lib/trainer/settings/settings_tab.dart:802-840`, `research_toggle`). Dışa aktarma veya paylaşma düğmesi yok.

### 9.2 Hangi olaylar gerçekten üretiliyor

| Olay | Üretildiği yer (dosya:satır) |
|---|---|
| appOpened | `lib/trainer/app/trainer_app.dart:249` |
| routeStepFinished | `research_log.dart:184-196` (`observe`), bağlantı `trainer_app.dart:245`; adımlar breath/review/lesson/echo/voice |
| onboardingFinished | `research_log.dart:199-202`, çağrı `trainer_app.dart:399` |
| paywallViewed | `lib/trainer/settings/premium_sheet.dart:68`, `:85` |
| rangeShareCardOpened | `lib/trainer/koro/range_test.dart:734` |
| rangeShareRequested | `lib/trainer/koro/range_test.dart:745-746` |

**Tanımlı olup lib'de hiç üretilmeyen 10 olay:** goalSelected, exerciseStarted, exerciseFinished, resultDetailsOpened, nextStepShown, nextStepApplied, calibrationFinished, microphonePermission, historyDeleted, profileDeleted. Her biri için lib'de `ProductEventName.<ad>` araması 0 sonuç verdi. Ortak plan bunu kendisi de açık iş olarak yazıyor: "Ders başladı/bitti olaylarını üret" (`docs/product/ORTAK_PLAN_2026-12-16.md:90`).

### 9.3 Diğer kanallar

**Sentry** (`lib/infrastructure/crash/crash_reporting.dart`):
- Yalnız `SENTRY_DSN` verilen derlemede açılıyor (`:16-20, :58-61`).
- Kullanıcı ve istek bilgisi siliniyor (`:49-55`); http breadcrumb'ları atılıyor (`:46-47`); dokunma breadcrumb'ları kapalı (`:38`).
- Uygulama kendi breadcrumb'ını ya da olayını göndermiyor.
- `enableAutoSessionTracking` kodda ayarlanmamış. SDK varsayılanıyla Release Health oturum sayımı açık olabilir; panelde **doğrulanmadı**. Bu sayım kohort retention aracı değil.

**RevenueCat** (`lib/infrastructure/purchases/revenuecat_observer.dart`):
- Yalnız gözlemci modda; yalnız `OnlineConfig.enabled` iken başlatılıyor (`lib/main.dart:21-31`).
- `appUserID`, Supabase `auth.users.id` (`:61, :83`). Oturum yokken SDK'nın anonim kimliği kullanılıyor.
- Gelir analitiği (MRR, deneme, churn) veriyor (`:1-7`). Kullanım retention'ı için tasarlanmamış; panel **doğrulanmadı**.

**Supabase:** uygulama günlük aktivite olayı göndermiyor. Haftalık iki dolaylı kayıt var:
- **`rank_weeks`**: `(user_id, week_start, xp, updated_at)` (`supabase/migrations/20261204120000_rankings.sql:43-49`). `rank_report_week` RPC'siyle yazılıyor (`:231-246`), çağrı `lib/infrastructure/ranking/supabase_ranking_backend.dart:110-112` ve `lib/application/ranking/ranking_controller.dart:208, 265-268`. Yalnız girişli ve sıralamaya katılan kullanıcılar için, hafta çözünürlüğünde.
- **`practice_weeks`**: `(choir_id, member_id, week_start, days 0-7, accuracy)` (`supabase/migrations/20261114120300_choir_league.sql:22-30, :72-75`). Koro ligi şarkıcısı düğmeye basınca elle paylaşılıyor (`lib/choir/app/league_screen.dart:131-141`).
- 15 migration'ın hiçbirinde `events`, `app_opens` veya `daily_active` benzeri bir tablo yok.

**Cihaz içi kayıtlar:**
- `TrainerStore.days`: `Map<dayKey, DayActivity>`, alanlar questions/correct/sessions (`lib/trainer/state/trainer_store.dart:135-150, :270`). Yazıldığı yerler `:557, :1177, :1207, :1215`. Kalıcı anahtarı `'days'` (`:1419`; okuma `:1555`), kayıt dosyası `ear_trainer` (`:45-55`). Budanmıyor. Yalnız **çalışma günlerini** tutuyor, uygulama açılışını tutmuyor; cihazdan çıkmıyor.
- `ReviewPilotSink`: yalnız `kDebugMode` ve `REVIEW_PILOT_DEVICE_QA` ile açık bir QA günlüğü (`trainer_app.dart:110-119`); dağıtılan sürümlerde kapalı.
- Kalıcı install-id, cihaz kimliği, "ilk açılış tarihi" veya açılış sayacı alanı **bulunmadı** (`installId|deviceId|firstLaunch|firstOpen|install_date` araması lib'de 0 sonuç).

### 9.4 D1/D7/D30 ölçülebilir mi?

**Sonuç: merkezi olarak ölçülemez; yalnız kısmi ve dolaylı vekil göstergeler var.**

Gerekçe:
- **Sunucuya giden günlük aktivite veya açılış olayı yok.** Olay sözleşmesinin ağ hedefi yok (`product_event.dart:144-148`).
- **ResearchLog D1/D7 hesaplamaya yeterli değil:** açılış olaylarını izinle ve dakika hassasiyetinde cihazda tutuyor, ama dışa aktarma yolu yok. Kurulum kohortunu belirleyecek ilk açılış tarihi de tutulmuyor. İlk `appOpened` ancak izin verildiği andan sonra kaydediliyor (`research_log.dart:122-129`).
- **Vekil göstergeler:**
  - `rank_weeks`: girişli ve katılan kullanıcılarda haftalık XP. Hafta çözünürlüğü D1 için yetersiz; D7/D30'a yalnız kabaca ve seçilmiş bir alt kümede yaklaşır.
  - `practice_weeks`: koro ligi, elle paylaşım.
  - RevenueCat müşteri kayıtları: doğrulanmadı.
  - App Store Connect ve Play Console'un kendi retention raporları: kod dışında, **doğrulanmadı**.
- **Cihaz içi `DayActivity`:** tek kullanıcı için çalışma günü serisi verebilir, ama toplu analiz için kullanılamaz.

---

## 10. Test yapısı

`test/trainer/screenshot_tour_test.dart` istenildiği gibi **incelenmedi**. Yalnız dosya ve satır sayılarına girdi.

### 10.1 Boyut ve dağılım

- **342 Dart dosyası / 73.224 satır.**
  - 330 `*_test.dart`.
  - 12 destek dosyası: `test/flutter_test_config.dart`, `test/support/*` (8 dosya), `test/choir/support/*` (3 dosya).
- **Yaklaşık 2.643 test bildirimi:** 1.885 `test(` ve 758 `testWidgets(`. Satır başı regex ile sayıldı; sayı yaklaşık.
- `flutter_test_config.dart`, her testten önce yerel ayarı `tr_TR` yapıyor ve `Lang.en = false` diye sıfırlıyor. Global dil durumu nedeniyle bu gerekli.

| Klasör | Dosya | Satır |
|---|---:|---:|
| test/trainer | 112 | 26.526 |
| test/domain | 74 | 13.275 |
| test/choir | 24 | 8.724 |
| test/features | 43 | 8.440 |
| test/application | 28 | 7.116 |
| test/infrastructure | 31 | 5.245 |
| test/tool | 11 | 1.646 |
| test/app | 5 | 964 |
| test/support | 8 | 611 |
| test/teacher_review | 3 | 296 |
| test/site | 1 | 117 |
| kökte `widget_test.dart` ve `flutter_test_config.dart` | 2 | ~280 |

### 10.2 En büyük test dosyaları

| Satır | Dosya |
|---:|---|
| 2.161 | test/trainer/learning_package_test.dart |
| 862 | test/trainer/melody_echo_test.dart |
| 796 | test/trainer/goal_onboarding_test.dart |
| 756 | test/infrastructure/purchases/purchase_service_test.dart |
| 756 | test/choir/choir_events_test.dart |
| 752 | test/choir/choir_screens_test.dart |
| 734 | test/domain/human_review_operations_test.dart (yalnız erişilemeyen koda karşı) |
| 696 | test/trainer/trainer_app_test.dart |
| 681 | test/application/single_tone_session_test.dart |
| 674 | test/choir/choir_screenshot_tour_test.dart |
| 625 | test/trainer/clap_and_language_test.dart |
| 622 | test/tool/pilot_analysis_test.dart |
| 618 | test/trainer/today_glass_preview_test.dart |
| 577 | test/trainer/trainer_pitch_sing_session_test.dart |
| 568 | test/trainer/screenshot_tour_test.dart (incelenmedi) |
| 564 | test/features/weekly_goal_test.dart (eski kabuk) |
| 546 | test/trainer/range_ladder_test.dart |
| 523 | test/choir/range_board_test.dart |
| 511 | test/choir/choir_domain_test.dart |
| 508 | test/choir/support/fake_choir_remote.dart (destek dosyası) |

### 10.3 Golden ve ekran görüntüsü testleri

- **Piksel golden karşılaştırması yok.** İncelenen dosyalarda `matchesGoldenFile` 0 kez geçiyor; test altında `goldens/` klasörü ya da PNG yok.
- **Veri golden'ı var:** `test/trainer/thinking_orb_golden.json`, `thinking_orb_test.dart:14` tarafından okunuyor.
- **Ekran görüntüsü dışa aktaran 8 test dosyası var** (`toImage`/`RepaintBoundary` ile PNG yazıyorlar). Hepsi `--dart-define` ile açılıyor; değişken verilmezse `skip` ediliyor ya da yazmıyor. Yani karşılaştırma yapan regresyon testleri değiller.

| Dosya | Açan değişken |
|---|---|
| test/choir/choir_screenshot_tour_test.dart | `TOUR_DIR` (:48, :150) |
| test/trainer/welcome_sign_in_test.dart | `TOUR_DIR` (:31, :265) |
| test/trainer/design_language_sheet_test.dart | `TOUR_DIR` (:17, :84) |
| test/trainer/today_glass_preview_test.dart | `TOUR_DIR` (:18, :587) |
| test/trainer/mobile_hierarchy_test.dart | `HIERARCHY_SHOTS` (:11) |
| test/trainer/exercise_designs_test.dart | `EXERCISE_DESIGNS` (:150-151) |
| test/trainer/clap_gallery_test.dart | `CLAP_PREVIEW` (:48) |
| test/site/site_shots_test.dart | `SITE_SHOTS` (:18) |

Liste `toImage(`, `takeScreenshot` ve `RepaintBoundary` aramasıyla çıkarıldı; `screenshot_tour_test.dart` aramaya dahil edilmedi.

### 10.4 Testlerle erişilemeyen kod arasındaki bağ

Ayrıntı 1.6'da.
- 103 test dosyası en az bir erişilemeyen lib dosyasını doğrudan import ediyor.
- 13 test dosyası (2.185 satır) yalnız erişilemeyen kodu sınıyor.
- `test/features` (43 dosya / 8.440 satır) büyük ölçüde eski kabuğu sınıyor. Bu, testlerin önemli bir kısmının üretimde çalışmayan kodu korumak için harcandığını gösteriyor.

---

## Ölçülmeyenler / sınırlar

- **Çalışma zamanı ölçülmedi.** Uygulama ve testler çalıştırılmadı. Tema karışması (4.1) ve görsel tutarsızlıklar statik çıkarım.
- **Sayım yöntemi.** Sembol kullanımları ad eşleşmesiyle sayıldı. Analyzer düzeyinde çözümleme yapılmadı. Fonksiyon ve değişken ölü kodu raporlanmadı; yöntem string interpolasyonunu kaçırıyordu.
- **TrainerStore belgesinin gerçek boyutu** ve 1 MB sınırına uzaklığı ölçülmedi.
- **Paket ve uygulama boyutu ölçülmedi:** `shared_preferences` ve `web` eklentilerinin mobil derlemeye girip girmediği, bağımlılıkların uygulama boyutuna etkisi.
- **Analitik panelleri doğrulanmadı:** Sentry, RevenueCat, App Store Connect ve Play Console'daki retention verisi (9. bölüm).
- **Test kapsamı (coverage) ölçülmedi.**
- **Etiket sınıflaması** (eski / gelecek / akor / test yardımcısı / ölü) yol ve dosya başı belge yorumlarına göre elle yapıldı. "Gelecek özellik" grubunun gerçekten planda olup olmadığı ürün kararı.
