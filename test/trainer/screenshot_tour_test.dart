// Visual tour for design review, not a regression gate. Renders key screens
// with the app's real fonts into PNG files:
//   flutter test test/trainer/screenshot_tour_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
// Add --dart-define=TOUR_TEXT_SCALE=1.6 to check large system text (older
// learners); layout overflows are then listed instead of failing the tour.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/practice_reminder.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/learn/skill_screen.dart';
import 'package:resonia/trainer/learn/session_end.dart';
import 'package:resonia/trainer/practice/practice_setup.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';
import 'package:resonia/trainer/settings/membership_screen.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');
const _textScale = String.fromEnvironment('TOUR_TEXT_SCALE');

void main() {
  testWidgets('screenshot tour', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    var n = 0;
    final overflows = <String>[];
    if (_textScale.isNotEmpty) {
      tester.platformDispatcher.textScaleFactorTestValue = double.parse(
        _textScale,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        final text = details.exceptionAsString();
        if (text.contains('overflowed')) {
          final at = details
              .toString()
              .split('\n')
              .firstWhere((l) => l.contains('lib/'), orElse: () => '');
          overflows.add('${n + 1}: ${text.split('\n').first} $at');
        } else {
          previous?.call(details);
        }
      };
      addTearDown(() => FlutterError.onError = previous);
    }

    final boundary = GlobalKey();
    final skipped = <String>[];
    Future<void> shotOnce(String name) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        // Mascot images decode on real I/O, which fake time cannot advance.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_dir/${(++n).toString().padLeft(2, '0')}_$name.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    // A long page is shot in parts: scroll by most of a screen until the
    // end (at most four parts).
    Future<void> shot(String name) async {
      await shotOnce(name);
      for (var part = 2; part <= 4; part++) {
        final lists = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .hitTestable();
        if (lists.evaluate().isEmpty) return;
        final state = tester.state<ScrollableState>(lists.last);
        final pos = state.position;
        if (pos.pixels >= pos.maxScrollExtent - 4) break;
        pos.jumpTo(
          math.min(
            pos.maxScrollExtent,
            pos.pixels + pos.viewportDimension * 0.8,
          ),
        );
        await shotOnce('$name-$part');
      }
      final lists = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      for (final e in lists.evaluate()) {
        final st = (e as StatefulElement).state as ScrollableState;
        if (st.position.pixels != 0) st.position.jumpTo(0);
      }
      await tester.pump();
    }

    Future<void> tap(Finder f, {int ms = 700}) async {
      // Off-screen list items are not built: drag the page until it is.
      for (var i = 0; i < 12 && f.hitTestable().evaluate().isEmpty; i++) {
        if (find.byType(Scrollable).hitTestable().evaluate().isEmpty) break;
        await tester.drag(
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, -250),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      if (f.evaluate().isEmpty) {
        // The app moved on since this step was written: note it, go on.
        skipped.add(f.toString());
        return;
      }
      await tester.tap(f.first, warnIfMissed: false);
      for (var i = 0; i < ms ~/ 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Finder key(String k) => find.byKey(Key(k));

    // tap() may have dragged the page while hunting for its target.
    Future<void> toTop() async {
      for (final e in find.byType(Scrollable).evaluate()) {
        final st = (e as StatefulElement).state as ScrollableState;
        if (st.position.pixels != 0) st.position.jumpTo(0);
      }
      await tester.pump(const Duration(milliseconds: 300));
    }

    final store = TrainerStore(
      MemoryTrainerPersistence(),
      clock: () => DateTime(2026, 10, 29, 9),
    );
    await store.load();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: TrainerApp(
          store: store,
          audio: TrainerAudio.silent(),
          reminders: PracticeReminderCoordinator(
            preferences: InMemoryPracticePreferences(),
            platform: UnavailablePracticeReminderPlatform(),
          ),
          history: InMemoryResultHistory(),
          liveAudio: false,
          startupCleanup: () async {},
        ),
      ),
    );
    await shot('welcome');
    await tap(key('ob_lets_go'));
    await shot('welcome_login');
    await tap(key('get_started'));
    await shot('ob_listen');
    await tap(key('ob_continue'));
    await shot('ob_name');
    await tester.enterText(key('ob_name'), 'Ayşe');
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot('ob_name_typed');
    await tap(key('ob_continue'));
    await tap(key('goal_choir'));
    await shot('ob_goal');
    await tap(key('ob_continue'));
    await tap(key('level_beginner'));
    await shot('ob_level');
    await tap(key('ob_continue'));
    await tap(key('minutes_10'));
    await shot('ob_minutes');
    await tap(key('ob_continue'));
    await shot('ob_ready');
    await tap(find.text('Ana sayfaya git'));
    await shot('home');

    await tap(key('tab_1'));
    await tap(key('cat_ear'));
    await tap(key('skill_interval'));
    await shot('skill_interval');
    await tap(key('skill_next'));
    await shot('intro_slide');
    // The intro has three slides; the last "next" returns to the path.
    await tap(key('lesson_next'));
    await tap(key('lesson_next'));
    await tap(key('lesson_next'));
    await tap(key('skill_next'));
    // A lesson opens on its first question; Explain and Sing are chips.
    await shot('lesson_practice');
    await tap(key('lead_learn'));
    await shot('lesson_listen');
    await tap(key('lesson_next'));
    await tap(key('lead_sing'));
    await shot('lesson_sing');
    await tap(key('lesson_next'), ms: 1200);
    // Leave the lesson.
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    // Today's route: the unmeasured breathing guide, mid-cycle.
    await tap(key('tab_0'));
    await tap(key('today_begin'));
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot('breath');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    // Session end: measured vs not measured, details collapsed.
    const endConfig = QuizConfig(
      trainer: TrainerKind.interval,
      pool: ['m3', 'M3', 'P5'],
      length: 8,
    );
    final endQuestions = QuizGenerator(
      endConfig,
      random: math.Random(3),
    ).session();
    store.markBreathDone();
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => SessionEnd(
          summary: QuizSummary([
            for (var i = 0; i < endQuestions.length; i++)
              AnswerRecord(endQuestions[i], i != 2),
          ]),
          title: 'Aralıklar',
          retryConfig: endConfig,
          onDone: () {},
        ),
      ),
    );
    await shot('session_end');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    await tap(key('tab_1'));
    await tap(key('cat_ear'));
    await tap(key('skill_pitch'));
    await tap(key('skill_free'));
    await shot('practice_setup_pitch');
    await tap(key('practice_now'), ms: 400);
    await shot('quiz_identify_playing');
    await tap(find.bySemanticsLabel('Sol'), ms: 300);
    await shot('quiz_feedback');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 3));

    nav.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const PracticeSetupScreen(trainer: TrainerKind.progression),
      ),
    );
    await shot('practice_setup_progressions');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    // Seed some evidence so the stats screens have data.
    for (final (k, item, ok) in [
      (TrainerKind.chord, 'maj', true),
      (TrainerKind.chord, 'maj', true),
      (TrainerKind.chord, 'min', false),
      (TrainerKind.chord, 'min', true),
      (TrainerKind.chord, 'dim', false),
      (TrainerKind.interval, 'P5', true),
    ]) {
      store.recordAnswer(k, item, ok);
    }
    await tap(key('tab_2'));
    await shot('progress');
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const TrainerStatsScreen(trainer: TrainerKind.chord),
      ),
    );
    await shot('stats_chord');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));
    await tap(key('open_settings'));
    await shot('settings');
    nav.push(MaterialPageRoute<void>(builder: (_) => const MembershipScreen()));
    await shot('membership');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    await tap(key('tab_1'));
    await shot('voice_hub');
    // STRAT-04 design 2: the ear block (with "Kaç ses") opens the tab and
    // the voice block (range test) follows it.
    // The tap helper drags the first scrollable, which here is the
    // horizontal chip row; bring library cards into view on the list.
    Future<void> reveal(Finder f) async {
      final list = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      for (final delta in [-300.0, 300.0]) {
        if (f.hitTestable().evaluate().isNotEmpty) return;
        try {
          await tester.scrollUntilVisible(f, delta, scrollable: list);
        } on StateError {
          // Not in this direction; try the other one.
        }
      }
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tap(key('cat_ear'));
    await reveal(key('koro_voices'));
    await tap(key('koro_voices'));
    await shot('voice_count');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 3));
    await tap(key('cat_voice'));
    await reveal(key('koro_range'));
    await tap(key('koro_range'));
    await shot('range_intro');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 3));

    // DESIGN-20: the note trainer's first intro page and its "Hangisi Do?"
    // question: chosen key, then a wrong answer's comparison.
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonFlow(node: trainerPaths[TrainerKind.pitch]!.nodes.first),
      ),
    );
    await shot('pitch_intro');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(milliseconds: 600));
    final findQ = QuizGenerator(
      const QuizConfig(trainer: TrainerKind.pitch, pool: ['0', '2', '4']),
      random: math.Random(5),
    ).find(target: '0', choices: 3);
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => QuizView(
          title: 'Ayırt et',
          questions: [findQ, findQ],
          forceHints: true,
          record: false,
          onFinished: (_) {},
        ),
      ),
    );
    await shot('pitch_find');
    await tap(key('quiz_find_reference'));
    await shot('pitch_find_choices');
    final wrongKey = findQ.correctIndex == 1 ? 'A' : 'B';
    await tap(find.bySemanticsLabel('Ses $wrongKey'), ms: 300);
    await shot('pitch_find_chosen');
    await tap(key('quiz_find_submit'), ms: 600);
    await shot('pitch_find_review');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    // Lesson lead above an identify question: the sound strip, the quiet
    // Anlat/Söyle links and the answer grid (a new item, then a review).
    final scaleNodes = trainerPaths[TrainerKind.scale]!.nodes;
    for (final node in [
      scaleNodes.firstWhere((n) => n.newItems.contains('harmonic_minor')),
      scaleNodes.firstWhere((n) => n.newItems.isEmpty && n.items.length > 2),
    ]) {
      nav.push(MaterialPageRoute<void>(builder: (_) => LessonFlow(node: node)));
      await shot('lesson_lead_${node.newItems.isEmpty ? 'review' : 'new'}');
      // The explanation page behind "Anlat", and the sing page.
      if (node.newItems.isNotEmpty) {
        await tap(key('lead_learn'));
        await shot('lesson_meet');
        await tap(key('lesson_next'));
        await tap(key('lead_sing'));
        await shot('lesson_sing_page');
      }
      nav.popUntil((r) => r.isFirst);
      await tester.pump(const Duration(milliseconds: 600));
    }

    // DESIGN-23: clap rhythm ready, count-in and a passed round.
    final ear = _TourEar();
    final rhythm = clapLadder.first;
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => ClapRhythmScreen(player: _TourPlayer(), listener: ear),
      ),
    );
    await shot('clap_ready');
    await tap(key('clap_start'), ms: 0);
    await tester.pump();
    await tester.pump(
      Duration(milliseconds: clapLeadInMs + rhythm.onsetsMs.last + 600),
    );
    await shotOnce('clap_count_in');
    await tester.pump(Duration(milliseconds: (4 * 60000 / rhythm.bpm).round()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    for (final o in rhythm.onsetsMs) {
      ear.clap(o + 500);
      await tester.pump(const Duration(milliseconds: 1));
    }
    await tester.pump();
    await shot('clap_result');
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));

    // STRAT-03: every ear trainer's path, free practice and statistics.
    for (final kind in TrainerKind.values) {
      for (final (label, page) in <(String, Widget)>[
        ('skill', SkillScreen(trainer: kind)),
        ('practice', PracticeSetupScreen(trainer: kind)),
        ('stats', TrainerStatsScreen(trainer: kind)),
      ]) {
        nav.push(MaterialPageRoute<void>(builder: (_) => page));
        await shot('${label}_${kind.id}');
        nav.popUntil((r) => r.isFirst);
        await tester.pump(const Duration(milliseconds: 600));
      }
    }

    // Settings and its pickers.
    await tap(key('tab_0'));
    await toTop();
    await tap(key('open_settings'));
    for (final k in [
      'settings_goal',
      'settings_level',
      'settings_minutes',
      'settings_part',
      'settings_language',
    ]) {
      await tap(key(k));
      await shotOnce(k);
      await tester.tapAt(const Offset(20, 60));
      await tester.pump(const Duration(milliseconds: 600));
    }
    nav.popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 1));
    // ignore: avoid_print
    print('TOUR shots: $n, skipped steps: ${skipped.length}');
    if (_textScale.isNotEmpty) {
      // ignore: avoid_print
      print('TOUR overflows at ${_textScale}x: ${overflows.length}');
      // ignore: avoid_print
      overflows.forEach(print);
    }
    for (final k in skipped) {
      // ignore: avoid_print
      print('TOUR skipped: $k');
    }
  });
}

class _TourEar implements ClapListener {
  @override
  final MeasurementSource source = MeasurementSource.mock;
  void Function(int ms)? _onClap;
  void clap(int ms) => _onClap?.call(ms);
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> start(void Function(int ms) onClap) async => _onClap = onClap;
  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

class _TourPlayer implements ReferenceClipPlayer {
  @override
  Future<PlaybackHandle> playWav(List<int> wavBytes) async =>
      PlaybackHandle(Future.value());
  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}
