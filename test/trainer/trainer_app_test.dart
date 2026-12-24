import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/coach_service.dart';
import 'package:resonia/application/account_consent_controller.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/practice_reminder.dart';
import 'package:resonia/application/premium_entitlement.dart';
import 'package:resonia/application/ranking/ranking_backend.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/domain/ranking/ranked_attempt.dart';
import 'package:resonia/domain/account_consent.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';
import 'package:resonia/infrastructure/purchases/purchase_service.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/domain/kept_takes.dart';
import 'package:resonia/trainer/ranking/ranking_scope.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../choir/support/fake_consent_backend.dart';

/// Most trainer tests exercise the skill-path lessons, so their learner
/// has left the package ('package': 'none') unless the doc says otherwise.
/// Package behaviour itself is covered by [packageStore] and
/// learning_package_test.dart.
TrainerStore memoryStore([Map<String, Object?>? doc]) => TrainerStore(
  MemoryTrainerPersistence({'package': TrainerStore.noPackage, ...?doc}),
  clock: () => DateTime(2026, 10, 29, 9),
);

/// A store with no package decision: everyone starts Müziğe Başlangıç.
TrainerStore packageStore([Map<String, Object?>? doc]) => TrainerStore(
  MemoryTrainerPersistence(doc),
  clock: () => DateTime(2026, 10, 29, 9),
);

class _History extends InMemoryResultHistory {
  bool fail = false;
  int clears = 0;

  @override
  Future<void> clear() async {
    if (fail) throw StateError('storage private detail');
    clears++;
    await super.clear();
  }
}

/// Real file IO never completes inside the widget test's fake clock.
class _Choir extends ChoirStore {
  _Choir()
    : super(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => Directory.systemTemp,
      );

  bool fail = false;
  int clears = 0;

  @override
  Future<void> clearAll() async {
    if (fail) throw StateError('storage private detail');
    clears++;
  }
}

class _Reminders implements PracticeReminderPlatform {
  int cancels = 0;

  @override
  Future<ReminderPermission> permission() async =>
      ReminderPermission.authorized;
  @override
  Future<ReminderPermission> requestPermission() async =>
      ReminderPermission.authorized;
  @override
  Future<void> scheduleDaily(PracticeReminderTime time) async {}
  @override
  Future<void> cancelDaily() async => cancels++;
  @override
  Future<bool> openSettings() async => false;
}

Widget app(
  TrainerStore store, {
  ResultHistoryRepository? history,
  PracticeReminderCoordinator? reminders,
  ChoirStore? choir,
  Future<OrphanCleanupReport> Function()? purgeTemp,
  PremiumEntitlement? premium,
  AccountConsentController? consent,
  CoachService? coach,
  KeptTakeStore? keptTakes,
}) => TrainerApp(
  keptTakes: keptTakes,
  store: store,
  premium: premium,
  consent: consent,
  coach: coach,
  audio: TrainerAudio.silent(),
  reminders:
      reminders ??
      PracticeReminderCoordinator(
        preferences: InMemoryPracticePreferences(),
        platform: UnavailablePracticeReminderPlatform(),
      ),
  history: history ?? InMemoryResultHistory(),
  choir: choir ?? _Choir(),
  purgeTempAudio: purgeTemp ?? () async => const OrphanCleanupReport(),
  liveAudio: false,
  startupCleanup: () async {},
);

/// Counts silent store syncs and keeps the consent hook (CONSENT-01).
class _SyncPurchases extends PurchaseService {
  _SyncPurchases() : super(playStore: false);
  int syncs = 0;
  void Function()? onConsentRequired;

  @override
  void listen({
    required void Function() onPurchased,
    void Function(String message)? onError,
    void Function()? onConsentRequired,
  }) => this.onConsentRequired = onConsentRequired;

  @override
  void stop() {}

  @override
  Future<bool> syncOwned() async {
    syncs++;
    return false;
  }
}

Future<void> settle(WidgetTester tester, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    // Surface layout/build errors at the step that caused them.
    final e = tester.takeException();
    if (e != null) fail('Unexpected exception while settling: $e');
  }
}

/// INTRO-02: the welcome first shows only the words and "Let's get
/// started"; the sign-in choices (and `get_started`) come after it. Taps it
/// when [until] is not on screen yet and the button is.
Future<void> passWelcomeWords(WidgetTester tester, {Finder? until}) async {
  final letsGo = find.byKey(const Key('ob_lets_go'));
  if (until != null && until.evaluate().isNotEmpty) return;
  if (letsGo.evaluate().isEmpty) return;
  await tester.ensureVisible(letsGo);
  await tester.pump();
  await tester.tap(letsGo);
  await settle(tester);
}

Future<void> tapKey(
  WidgetTester tester,
  String key, {
  int settleMs = 600,
}) async {
  final finder = find.byKey(Key(key));
  await passWelcomeWords(tester, until: finder);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester, settleMs);
}

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
  });

  // DESIGN-22: the saved appearance is applied at start, and the Today
  // button switches the palette in place and saves the choice.
  testWidgets('appearance is restored and toggles in place', (tester) async {
    addTearDown(() => TC.use(TrainerBrightness.light));
    final saved = MemoryTrainerPersistence({
      'onboardingDone': true,
      'setupDone': true,
      'darkMode': true,
    });
    final store = TrainerStore(saved, clock: () => DateTime(2026, 10, 29, 9));
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(TC.isDark, isTrue);
    // HOME-DECK-01: the switch lives in Settings, not on Today.
    expect(find.byKey(const Key('toggle_appearance')), findsNothing);
    await tapKey(tester, 'open_settings');
    Color canvas() => Theme.of(
      tester.element(find.byKey(const Key('settings_appearance'))),
    ).scaffoldBackgroundColor;
    expect(canvas(), TrainerPalette.dark.canvas);

    await tapKey(tester, 'settings_appearance');
    await tester.tap(find.text('Açık').last);
    await settle(tester);
    expect(TC.isDark, isFalse);
    expect(store.darkMode, isFalse);
    expect(canvas(), TrainerPalette.light.canvas);
    await settle(tester);
    expect(saved.document?['darkMode'], isFalse);

    final reopened = TrainerStore(
      MemoryTrainerPersistence(saved.document),
      clock: () => DateTime(2026, 10, 29, 9),
    );
    await reopened.load();
    expect(reopened.darkMode, isFalse);
  });

  // Onboarding journeys: goal_onboarding_test.dart (WIDE-01).
  testWidgets('settings reopens the microphone check', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'settings_mic_check');
    expect(find.text('Sesin net geliyor mu?'), findsOneWidget);
    expect(find.byKey(const Key('mic_check_start')), findsOneWidget);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);
    expect(find.byKey(const Key('settings_mic_check')), findsOneWidget);
  });

  testWidgets('trainer sheet opens the learn path and practice setup', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);

    // The skill grid lives on the Exercises tab.
    await tapKey(tester, 'tab_1');
    await tapKey(tester, 'cat_ear');
    await tapKey(tester, 'skill_interval');
    expect(find.text('BASAMAK 1'), findsOneWidget);
    expect(find.text('Başlarken'), findsWidgets);
    await tester.tap(find.byTooltip('Geri').first);
    await settle(tester);

    await tapKey(tester, 'skill_chord');
    await tapKey(tester, 'skill_free');
    expect(find.text('AKORLAR'), findsOneWidget);
    expect(find.byKey(const Key('practice_now')), findsOneWidget);
  });

  testWidgets('a practice quiz records answers and ends on the results', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);

    await tapKey(tester, 'tab_1');
    await tapKey(tester, 'cat_ear');
    await tapKey(tester, 'skill_pitch');
    await tapKey(tester, 'skill_free');
    await tapKey(tester, 'practice_now');
    // Pool is Do + Sol by default; answer every question with "Do".
    for (var q = 0; q < 8; q++) {
      expect(find.byKey(const Key('quiz_status')), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Do').first);
      await settle(tester, 400);
      if (find.text('Sonraki soru').evaluate().isNotEmpty) {
        await tester.tap(find.text('Sonraki soru'));
        await settle(tester, 400);
      } else if (find.text('Devam').evaluate().isNotEmpty) {
        await tester.tap(find.text('Devam'));
        await settle(tester, 400);
      } else if (find.textContaining('Bir daha dinle').evaluate().isNotEmpty) {
        await tester.tap(find.bySemanticsLabel('Sol').first);
        await settle(tester, 400);
      }
      await settle(tester, 2400);
    }
    expect(find.byKey(const Key('session_done')), findsOneWidget);
    expect(store.trainerReps(TrainerKind.pitch), 8);
    expect(find.text('Serbest çalışma bitti'), findsOneWidget);
    // The day streak is shown inline, no celebration modal.
    expect(find.text('1 gün üst üste çalıştın'), findsOneWidget);
    await tapKey(tester, 'session_done');
    expect(store.streak, 1);
  });

  testWidgets('question clock pauses while the exit dialog is open', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    await tapKey(tester, 'cat_ear');
    await tapKey(tester, 'skill_pitch');
    await tapKey(tester, 'skill_free');
    await tapKey(tester, 'practice_now');
    await tester.tap(find.byTooltip('Geri').first);
    await settle(tester);
    expect(find.text('Pratik bitsin mi?'), findsOneWidget);
    await settle(tester, 20000); // longer than the 15 s limit
    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(find.text('Süre doldu'), findsNothing);
    expect(find.text('1/8'), findsOneWidget);
    expect(store.trainerReps(TrainerKind.pitch), 0);
    // Leave cleanly so no timers outlive the test.
    await tester.tap(find.byTooltip('Geri').first);
    await settle(tester);
    await tester.tap(find.text('Oturumu bitir'));
    await settle(tester, 1500);
  });

  testWidgets('intro node completes and unlocks the first lesson', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'today_begin');
    // Today's route opens with the unmeasured breathing guide; skip it.
    await tapKey(tester, 'breath_skip');
    final path = trainerPaths[TrainerKind.pitch]!;
    final intro = path.nodes.first;
    expect(find.text(path.introSlides.first.title), findsOneWidget);
    while (find.byKey(const Key('lesson_next')).evaluate().isNotEmpty &&
        !store.isComplete(intro.id)) {
      await tapKey(tester, 'lesson_next');
    }
    expect(store.isComplete(intro.id), isTrue);
    // Today's session continues into lesson 1's explicit first-listen stage;
    // question helpers appear only after the reference is heard.
    expect(find.byKey(const Key('quiz_find_reference')), findsOneWidget);
    expect(find.byKey(const Key('lead_learn')).hitTestable(), findsNothing);
    await tester.tap(find.bySemanticsLabel('Dinle'));
    await settle(tester);
    expect(find.byKey(const Key('lead_learn')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('lesson_next')), findsNothing);
    expect(find.text('1/8'), findsOneWidget);
  });

  testWidgets('voice tab lists the workshop and opens the voice-count drill', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    expect(find.text('Egzersizler'), findsWidgets);
    // SERBEST-01: areas are pages; the chord placeholder waits in the exam
    // one as a muted "coming soon" line.
    expect(find.text('Ses aralığını ölç'), findsNothing);
    await tapKey(tester, 'cat_voice');
    expect(find.text('Ses aralığını ölç'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);
    await tapKey(tester, 'cat_exam');
    expect(find.text('YAKINDA'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);
    await tapKey(tester, 'cat_ear');
    await tapKey(tester, 'koro_voices');
    expect(find.text('Kaç ses duyuyorsun?'), findsOneWidget);
    await tapKey(tester, 'voices_3');
    await tapKey(tester, 'voices_next');
    expect(find.text('2/10'), findsOneWidget);
  });

  testWidgets('exercise categories filter the library', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    expect(find.byKey(const Key('free_hero')), findsOneWidget);
    expect(find.byKey(const Key('lib_recent')), findsNothing);
    await tapKey(tester, 'cat_ear');
    expect(find.byKey(const Key('skill_pitch')), findsOneWidget);
    // The lesson Today would open is named on its own path.
    expect(
      find.textContaining(
        '0 / ${trainerPaths[TrainerKind.pitch]!.lessonCount} ders · Sıradaki:',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('koro_range')), findsNothing);
    expect(find.byKey(const Key('lib_mock_exam')), findsNothing);
    expect(find.byKey(const Key('lib_breath')), findsNothing);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);

    // The full list looks through every area by name.
    await tapKey(tester, 'lib_all');
    await tester.enterText(find.byKey(const Key('lib_search')), 'nefes');
    await settle(tester);
    expect(find.byKey(const Key('lib_breath')), findsOneWidget);
    expect(find.byKey(const Key('lib_mock_exam')), findsNothing);
    expect(find.text('1 sonuç'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('lib_search')), 'zzz');
    await settle(tester);
    expect(find.text('Egzersiz bulunamadı'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('lib_search')), 'yanlış');
    await settle(tester);
    await tapKey(tester, 'koro_wrong_note');
    expect(find.byKey(const Key('wrong_note_start')), findsOneWidget);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);
    await tester.tap(find.byTooltip('Geri').last);
    await settle(tester);
    // What was opened last waits on the first page.
    expect(find.byKey(const Key('recent_koro_wrong_note')), findsOneWidget);
  });

  testWidgets('progress shows the range only as a draft and suggests '
      'a skill only with enough answers', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 9; i++) {
      store.recordAnswer(TrainerKind.chord, 'maj', i.isEven);
    }
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_2');
    await tester.scrollUntilVisible(
      find.byKey(const Key('stats_range')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Ölçülmedi'), findsOneWidget);
    expect(find.text('TASLAK ÖLÇÜM'), findsNothing);
    // Nine answers are not enough evidence for a suggestion.
    expect(find.byKey(const Key('stats_suggest')), findsNothing);
  });

  testWidgets('a measured range is labelled as a draft', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'koroRange': '48-67',
    });
    await store.load();
    for (var i = 0; i < 10; i++) {
      store.recordAnswer(TrainerKind.chord, 'maj', i.isEven);
    }
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_2');
    await tester.scrollUntilVisible(
      find.byKey(const Key('stats_suggest')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('TASLAK ÖLÇÜM'), findsOneWidget);
    expect(find.text('Ölçülmedi'), findsNothing);
    expect(find.textContaining('%50'), findsWidgets);
  });

  testWidgets('progress and settings speak to every learner, not only '
      'choir singers', (tester) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'voicePart': 'alto',
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_2');
    // A learner with no practice yet sees one invitation instead.
    expect(find.byKey(const Key('stats_empty')), findsOneWidget);
    expect(find.text('Pt'), findsNothing);
    store.recordAnswer(TrainerKind.chord, 'maj', true);
    await tapKey(tester, 'tab_0');
    await tapKey(tester, 'tab_2');
    expect(find.textContaining('Çırak için 490 XP'), findsOneWidget);
    // Two-letter day names, as on the Bugün week bar.
    for (final day in ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz']) {
      expect(find.text(day), findsOneWidget);
    }
    await tapKey(tester, 'open_settings');
    expect(find.text('SESİN'), findsOneWidget);
    expect(find.text('KORO'), findsNothing);
    expect(find.text('Alto'), findsWidgets);
    expect(find.text('Çalışma aralığım'), findsOneWidget);
  });

  testWidgets('a settings row toggles from anywhere on the row', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'settings_exercise');
    final before = store.hints;
    final title = find.text('Cevap ipuçları');
    await tester.ensureVisible(title);
    await tester.pump();
    await tester.tap(title);
    await settle(tester);
    expect(store.hints, !before);
  });

  testWidgets('settings reset returns to the welcome screen', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    expect(find.byKey(const Key('settings_part')), findsOneWidget);
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
  });

  testWidgets('delete my data also deletes kept takes', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final kept = InMemoryKeptTakeStore();
    await kept.keep(
      KeptTake(
        id: 'a',
        melodyId: 'l1-up',
        melodyName: 'Çıkış',
        contentVersion: 'echo-1',
        notes: const [60, 62, 64],
        level: 0,
        recordedAt: DateTime(2026, 10, 28),
        sampleRateHz: 16000,
      ),
      const [0.1, 0.2],
    );
    await tester.pumpWidget(app(store, keptTakes: kept));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(await kept.list(), isEmpty);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
  });

  testWidgets('delete my data also forgets the rankings nickname and bests', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    final ranking = RankingScope.maybeRead(
      tester.element(find.byKey(const Key('settings_part'))),
    )!;
    ranking.profile = const RankingProfile(
      nickname: 'Ada',
      friendCode: 'ABC123',
    );
    ranking.best['ex:draft-mixed:draft-1'] = RankedAttempt(
      correct: 5,
      total: 6,
      answerMs: 40000,
      at: DateTime.utc(2026, 12, 18),
    );
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
    expect(ranking.profile, isNull);
    expect(ranking.best, isEmpty);
  });

  testWidgets('delete my data also clears results and reminders', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final history = _History();
    final preferences = InMemoryPracticePreferences();
    await preferences.saveReminderTime(
      PracticeReminderTime(hour: 19, minute: 0),
    );
    final platform = _Reminders();
    final choir = _Choir();
    await tester.pumpWidget(
      app(
        store,
        history: history,
        choir: choir,
        reminders: PracticeReminderCoordinator(
          preferences: preferences,
          platform: platform,
        ),
      ),
    );
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
    expect(history.clears, 1);
    expect(choir.clears, 1);
    expect(platform.cancels, 1);
    expect(await tester.runAsync(preferences.loadReminderTime), isNull);
  });

  testWidgets('a temp recording that survives keeps the delete open', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    var report = const OrphanCleanupReport(failures: 1);
    await tester.pumpWidget(app(store, purgeTemp: () async => report));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.textContaining('Veriler silinemedi'), findsOneWidget);
    expect(store.onboardingDone, isTrue);

    report = const OrphanCleanupReport(removedDirectories: 1);
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
  });

  testWidgets('a failed delete stays in settings and can be retried', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final history = _History();
    final choir = _Choir()..fail = true;
    await tester.pumpWidget(app(store, history: history, choir: choir));
    await settle(tester);
    await tapKey(tester, 'open_settings');
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsNothing);
    expect(find.byKey(const Key('delete_data')), findsOneWidget);
    expect(find.textContaining('Veriler silinemedi'), findsOneWidget);
    expect(store.onboardingDone, isTrue);

    choir.fail = false;
    await tapKey(tester, 'delete_data');
    await tester.tap(find.text('Sil'));
    await settle(tester, 1200);
    expect(find.byKey(const Key('ob_lets_go')), findsOneWidget);
    expect(history.clears, 2);
    expect(choir.clears, 1);
  });

  testWidgets('an opened consent gate binds the store purchase once; a '
      'refused stream purchase refreshes consent', (tester) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    final backend = FakeConsentBackend();
    final users = StreamController<String?>.broadcast();
    addTearDown(users.close);
    final consent = AccountConsentController(
      backend,
      userId: () => 'u1',
      userChanges: users.stream,
    );
    addTearDown(consent.dispose);
    final purchases = _SyncPurchases();
    final premium = PremiumEntitlement(
      userId: () => 'u1',
      userChanges: users.stream,
      fetch: () async => false,
      purchases: purchases,
    );
    addTearDown(premium.dispose);

    await tester.pumpWidget(app(store, premium: premium, consent: consent));
    await settle(tester);
    expect(consent.gate, ConsentGate.needsBirthYear);
    expect(purchases.syncs, 0);

    // The server refused a stream purchase: consent is asked again.
    final before = backend.fetches;
    purchases.onConsentRequired!();
    await settle(tester);
    expect(backend.fetches, before + 1);
    expect(purchases.syncs, 0);

    // An adult year opens the gate: one silent sync, not on later refreshes.
    await consent.declareBirthYear(DateTime.now().toUtc().year - 30);
    await settle(tester);
    expect(consent.gate, ConsentGate.allowed);
    expect(purchases.syncs, 1);
    await consent.refresh();
    await settle(tester);
    expect(purchases.syncs, 1);
  });
}
