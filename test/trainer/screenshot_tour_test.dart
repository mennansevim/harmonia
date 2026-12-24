// Visual tour for design review, not a regression gate. Renders the app's
// main screens with its real fonts into numbered PNG files:
//   flutter test test/trainer/screenshot_tour_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
// Optional defines (ASTRA-01 review matrix):
//   TOUR_WIDTH=320       logical width (default 390; height 844, or 640)
//   TOUR_TEXT_SCALE=2    large system text; overflows are listed, not fatal
//   TOUR_DARK=true       the dark palette
//   TOUR_LANG=en         the English interface (default Turkish)
// The tour walks the app the way a new learner does (first run, first
// lesson, Today, Exercises, Progress, Profile), then opens every exercise
// kind of the programme on its own page. A step whose target is gone, or a
// picture identical to an earlier one, fails the tour: the app moved on and
// the step has to follow it (the old tour skipped 17 steps silently).
// Sound is silent, the clap listener is a mock and the sing pages have no
// microphone: these pictures say nothing about device or audio quality.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/practice_reminder.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/audio/audio_capture.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/trainer/app/trainer_app.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/dictation.dart';
import 'package:resonia/trainer/koro/range_test.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/learn/skill_screen.dart';
import 'package:resonia/trainer/practice/practice_setup.dart';
import 'package:resonia/trainer/settings/membership_screen.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';
import 'package:resonia/trainer/stats/streak_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/fake_clip_player.dart';
import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');
const _width = int.fromEnvironment('TOUR_WIDTH', defaultValue: 390);
const _textScale = String.fromEnvironment('TOUR_TEXT_SCALE');
const _dark = bool.fromEnvironment('TOUR_DARK');
const _lang = String.fromEnvironment('TOUR_LANG', defaultValue: 'tr');

/// Seeded rounds: the tour knows each answer, so it can show one right and
/// one wrong answer on purpose.
const _seed = 7;

void main() {
  testWidgets('screenshot tour', skip: _dir.isEmpty, (tester) async {
    final tour = _Tour(tester);
    await tour.setUp();
    packagePlayerOverride = () => tour.player;
    packageRandomOverride = () => math.Random(_seed);
    addTearDown(() {
      packagePlayerOverride = null;
      packageRandomOverride = null;
    });

    await _firstRun(tour);
    await _firstLesson(tour);
    await _today(tour);
    await _exercises(tour);
    await _rounds(tour);
    await _voiceAndRhythm(tour);
    await _progress(tour);
    await _profile(tour);
    await _catalogue(tour);
    tour.finish();
  });

  testWidgets('rhythm stages tour', skip: _dir.isEmpty, (tester) async {
    final tour = _Tour(tester);
    await tour.setUp();
    await tour.start(
      _Tour.newStore({'onboardingDone': true, 'setupDone': true}),
    );
    await _rhythmStages(tour);
    tour.finish();
  });
}

/// Welcome → sign-in choice → name, goal, level, minutes → plan ready.
Future<void> _firstRun(_Tour t) async {
  await t.start(_Tour.newStore());
  // The particle intro draws the logo first; the value line and the
  // button follow.
  await t.shotOnce('welcome_intro');
  await t.waitFor('ob_lets_go', seconds: 8);
  await t.shot('welcome');
  await t.tap('ob_lets_go');
  await t.waitFor('ob_login_panel', seconds: 6);
  await t.shot('welcome_login');
  await t.tap('get_started');
  await t.shot('ob_listen');
  await t.tap('ob_continue');
  await t.shot('ob_name');
  await t.enter('ob_name', _lang == 'en' ? 'Ayse' : 'Ayşe');
  await t.pumpFor(800);
  await t.shot('ob_name_typed');
  await t.tap('ob_continue');
  await t.tap('goal_exam');
  await t.shot('ob_goal');
  await t.tap('ob_continue');
  await t.tap('level_beginner');
  await t.shot('ob_level');
  await t.tap('ob_continue');
  await t.tap('minutes_10');
  // One picture: scrolling this page would turn the minutes dial.
  await t.shotOnce('ob_minutes');
  await t.tap('ob_continue');
  await t.shot('ob_ready');
}

/// The first lesson straight from the plan: examples, listening, a right
/// and a wrong answer, the round's result and the next route step.
Future<void> _firstLesson(_Tour t) async {
  await t.tap('today_session_begin', ms: 1200);
  await t.shot('lesson_examples');
  final level = draftPitchLevels.first;
  final round = PitchPairRound(level, math.Random(_seed));
  // The disc's own circle: under large text it shrinks to its smallest
  // size above its caption, and the middle of the pair is empty page.
  final disc = find.descendant(
    of: t.key('listen_play'),
    matching: find.byType(FittedBox),
  );
  for (var i = 0; i < PitchPairRound.items; i++) {
    await t.toTop();
    await t.revealFinder(disc);
    await t.tapFinder(disc, 'listen disc', ms: 300);
    if (i == 0) {
      await t.shotOnce('lesson_listening');
      t.player.end.complete();
      await t.pumpFor(600);
      await t.shotOnce('lesson_answer');
    }
    // The fourth answer is wrong on purpose: the review and its result.
    final pick = i == 3 ? 1 - round.correctOf(i) : round.correctOf(i);
    await t.tap('listen_option_$pick', ms: 600);
    if (i == 0) await t.shotOnce('lesson_right');
    if (i == 3) await t.shot('lesson_wrong');
    await t.tap('listen_next', ms: 600);
  }
  await t.shot('lesson_result');
  await t.tap('listen_done', ms: 1200);
  // The route goes on with the breathing guide (no microphone, no score).
  await t.waitFor('breath_start', seconds: 3);
  await t.shot('breath_ready');
  await t.tap('breath_start', ms: 2500);
  await t.shotOnce('breath_running');
  await t.popToRoot();
}

/// Today after the first lesson: the deck, the plan behind "details", the
/// streak calendar.
Future<void> _today(_Tour t) async {
  await t.tap('tab_0');
  await t.toTop();
  await t.shot('today');
  await t.tap('today_details');
  await t.shot('today_plan');
  // The plan's second tab: tomorrow's draft.
  await t.tapFinder(
    find.descendant(of: t.key('plan_tabs'), matching: find.byType(InkWell)),
    'plan tab 2',
    index: 1,
  );
  await t.shotOnce('today_plan_tomorrow');
  await t.popToRoot();
  t.push(const StreakScreen());
  await t.shot('streak');
  await t.popToRoot();
}

/// Exercises: the programme, the programme map, a level's check.
Future<void> _exercises(_Tour t) async {
  await t.tap('tab_1');
  await t.toTop();
  await t.shot('exercises');
  await t.tap('pkg_path');
  await t.shot('exercises_programme');
  await t.popToRoot();
  // The level check's own page (locked on the path until two steps are
  // clean on a second day).
  final first = programmeLevels.first;
  t.push(packageStepPage(packageOfLevel(first), first.check));
  await t.shot('level_check');
  await t.popToRoot();
}

/// Every exercise kind of the programme on its own page, as its step opens
/// it: the first step of each kind in programme order.
Future<void> _rounds(_Tour t) async {
  final seen = <PackageTaskKind>{
    // Already shown through the first lesson.
    PackageTaskKind.pitchPair,
    // Needs a microphone: _voiceAndRhythm shows the singing pages.
    PackageTaskKind.sing,
  };
  for (final level in programmeLevels) {
    for (final step in level.practice) {
      final task = step.task!;
      if (!seen.add(task.kind)) continue;
      t.push(
        packageExercise(
          task,
          title: step.title,
          stepLabel: 'Seviye ${level.number}',
          history: InMemoryResultHistory(),
        ),
      );
      await t.pumpFor(900);
      await t.shot('round_${task.kind.name}');
      await t.popToRoot();
    }
  }
}

/// The jelly rhythm screens: a clap round (heard by a mock) passed and
/// missed, an ears-only level, and the rhythm dictation.
Future<void> _rhythmStages(_Tour t) async {
  var ear = _TourEar();
  Future<void> toTurn(ClapRhythm rhythm, String start) async {
    await t.tap(start, ms: 0);
    await t.tester.pump();
    await t.tester.pump(Duration(milliseconds: clapLeadInMs + 700));
    await t.shotOnce('clap_listening');
    await t.tester.pump(Duration(milliseconds: rhythm.onsetsMs.last));
    await t.tester.pump();
    await t.tester.pump(const Duration(milliseconds: 300));
    await t.tester.pump();
  }

  Future<void> clap(Iterable<int> ms) async {
    for (final o in ms) {
      ear.clap(o + 500);
      await t.tester.pump(const Duration(milliseconds: 1));
    }
    await t.tester.pump();
  }

  final first = clapLadder.first;
  t.push(ClapRhythmScreen(player: _TourPlayer(), listener: ear));
  await t.shot('clap_ready');
  await toTurn(first, 'clap_start');
  await t.shotOnce('clap_turn');
  await clap(first.onsetsMs.take(2));
  await t.shotOnce('clap_turn_two');
  await clap(first.onsetsMs.skip(2));
  await t.shot('clap_result');
  await toTurn(first, 'clap_again');
  await clap([
    for (final (i, o) in first.onsetsMs.indexed)
      o + (i == 1 ? 90 : (i == 2 ? 230 : 0)),
  ]);
  await t.shot('clap_missed');
  await t.tap('clap_details');
  await t.shot('clap_details');
  await t.popToRoot();

  final level = t.store.clapLevel;
  t.store.clapLevel = clapLadder.length - 1;
  t.push(ClapRhythmScreen(player: _TourPlayer(), listener: ear));
  await t.shot('clap_blind');
  await t.tap('clap_level_picker');
  await t.shotOnce('clap_levels');
  t.nav.pop();
  await t.pumpFor(600);
  await toTurn(clapLadder.last, 'clap_start');
  await clap(clapLadder.last.onsetsMs);
  await t.shot('clap_long_result');
  await t.popToRoot();
  t.store.clapLevel = level;

  // As the phone's own microphone reports it: the pass opens a level.
  ear = _TourEar(source: MeasurementSource.microphone);
  t.push(ClapRhythmScreen(player: _TourPlayer(), listener: ear));
  await t.pumpFor(600);
  await toTurn(first, 'clap_start');
  await clap(first.onsetsMs);
  await t.shot('clap_first_pass');
  await toTurn(first, 'clap_again');
  await t.tap('clap_done');
  await t.shot('clap_silent');
  await t.popToRoot();
  t.store.clapLevel = level;
  t.push(
    ClapRhythmScreen(player: _TourPlayer(), listener: _TourEar(granted: false)),
  );
  await t.pumpFor(600);
  await t.tap('clap_start');
  await t.shot('clap_denied');
  await t.popToRoot();

  // The screen's own draws, in order.
  final draws = math.Random(_seed);
  final question = rhythmDictationQuestion(draws, 0);
  final player = FakeClipPlayer();
  t.push(RhythmDictationScreen(random: math.Random(_seed), player: player));
  await t.shot('dictation_ready');
  await t.tap('rhythm_dictation_play');
  await t.shot('dictation_playing');
  player.end.complete();
  await t.pumpFor(300);
  await t.shot('dictation_heard');
  final wrong = (question.answer + 1) % question.options.length;
  await t.tap('rhythm_option_$wrong');
  await t.shot('dictation_wrong');
  player.end = Completer<void>();
  await t.tap('rhythm_option_$wrong');
  await t.shot('dictation_compare');
  player.end.complete();
  await t.tap('rhythm_dictation_next');
  await t.pumpFor(300);
  await t.tap(
    'rhythm_option_${rhythmDictationQuestion(draws, 0).answer}',
    ms: 1500,
  );
  await t.shot('dictation_right');
  for (var n = 2; n <= rhythmDictationStreakToLevel; n++) {
    await t.tap('rhythm_dictation_next');
    final right = rhythmDictationQuestion(draws, 0).answer;
    await t.tap('rhythm_option_$right', ms: 900);
  }
  await t.shot('dictation_opened');
  t.store.answers.remove(rhythmDictationKey);
  await t.popToRoot();
}

/// The range test's intro and the unscored singing step without a
/// microphone, after the rhythm stages.
Future<void> _voiceAndRhythm(_Tour t) async {
  await _rhythmStages(t);
  await t.popToRoot();

  t.push(const RangeTestScreen());
  await t.shot('range_intro');
  await t.popToRoot();

  // The level's singing step from the programme page: without a device
  // microphone it says so (liveAudio is off in the tour).
  final sing = programmeLevels.first.singStep!;
  t.push(packageStepPage(packageOfLevel(programmeLevels.first), sing));
  await t.shot('sing_step');
  await t.popToRoot();
}

/// Progress before and after some answers, a skill's statistics.
Future<void> _progress(_Tour t) async {
  await t.tap('tab_2');
  await t.toTop();
  await t.shot('progress_first_day');
  for (final (k, item, ok) in [
    (TrainerKind.interval, 'M3', true),
    (TrainerKind.interval, 'M3', true),
    (TrainerKind.interval, 'm3', false),
    (TrainerKind.interval, 'P5', true),
    (TrainerKind.chord, 'maj', true),
    (TrainerKind.chord, 'min', false),
  ]) {
    t.store.recordAnswer(k, item, ok);
  }
  await t.pumpFor(600);
  await t.toTop();
  await t.shot('progress_some_answers');
  t.push(const TrainerStatsScreen(trainer: TrainerKind.interval));
  await t.shot('stats_interval');
  await t.popToRoot();
}

/// Profile: the settings list, its pickers and membership.
Future<void> _profile(_Tour t) async {
  await t.tap('tab_3');
  await t.toTop();
  await t.shot('profile');
  for (final k in [
    'settings_goal',
    'settings_level',
    'settings_minutes',
    'settings_language',
  ]) {
    await t.tap(k);
    await t.shotOnce(k);
    await t.tester.tapAt(const Offset(20, 60));
    await t.pumpFor(600);
  }
  await t.popToRoot();
  t.push(const MembershipScreen());
  await t.shot('membership');
  await t.popToRoot();
}

/// A learner who left the programme: the exercise catalogue, a skill path,
/// free practice (where intervals are short names) and a quiz question.
Future<void> _catalogue(_Tour t) async {
  await t.start(
    _Tour.newStore({
      'onboardingDone': true,
      'setupDone': true,
      'package': TrainerStore.noPackage,
    }),
  );
  await t.tap('tab_1');
  await t.toTop();
  await t.shot('catalogue');
  for (final (label, page) in <(String, Widget)>[
    ('skill_interval', const SkillScreen(trainer: TrainerKind.interval)),
    (
      'practice_interval',
      const PracticeSetupScreen(trainer: TrainerKind.interval),
    ),
  ]) {
    t.push(page);
    await t.shot(label);
    await t.popToRoot();
  }
  t.push(const PracticeSetupScreen(trainer: TrainerKind.interval));
  await t.pumpFor(600);
  await t.tap('practice_now', ms: 900);
  await t.shotOnce('practice_quiz');
  await t.popToRoot();
}

class _Tour {
  _Tour(this.tester);
  final WidgetTester tester;
  final boundary = GlobalKey();
  final player = FakeClipPlayer();
  late TrainerStore store;
  var _n = 0;
  final _missing = <String>[];
  final _overflows = <String>[];
  final _hashes = <String, String>{};
  final _repeats = <String>[];

  static TrainerStore newStore([Map<String, Object?>? doc]) => TrainerStore(
    MemoryTrainerPersistence({
      if (_dark) 'darkMode': true,
      'language': _lang,
      ...?doc,
    }),
    clock: () => DateTime(2026, 10, 29, 9),
  );

  Future<void> setUp() async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    final height = _width < 360 ? 640 : 844;
    view.devicePixelRatio = 3;
    view.physicalSize = Size(_width * 3.0, height * 3.0);
    addTearDown(view.reset);
    if (_textScale.isNotEmpty) {
      tester.platformDispatcher.textScaleFactorTestValue = double.parse(
        _textScale,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    // Overflows are what this tour looks for at large text: list them
    // with the screen they happened on instead of stopping.
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      if (text.contains('overflowed')) {
        final at = details
            .toString()
            .split('\n')
            .firstWhere((l) => l.contains('lib/'), orElse: () => '');
        _overflows.add('${_n + 1}: ${text.split('\n').first} $at');
      } else {
        previous?.call(details);
      }
    };
    addTearDown(() => FlutterError.onError = previous);
  }

  Future<void> start(TrainerStore next) async {
    store = next;
    await store.load();
    await tester.pumpWidget(const SizedBox());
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
    await pumpFor(600);
  }

  Finder key(String k) => find.byKey(Key(k));

  NavigatorState get nav =>
      tester.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> pumpFor(int ms) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Pumps until [k] is on screen; a target that never comes is missing.
  Future<void> waitFor(String k, {int seconds = 3}) async {
    for (var i = 0; i < seconds * 10; i++) {
      if (key(k).evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    _missing.add('wait $k');
  }

  Future<void> tap(String k, {int ms = 700}) async {
    final f = key(k);
    await reveal(k);
    if (f.evaluate().isEmpty) {
      _missing.add('tap $k');
      return;
    }
    await tester.tap(f.first, warnIfMissed: false);
    await pumpFor(ms);
  }

  /// Off-screen list items are not built: drag the page until [k] is.
  Future<void> reveal(String k) => revealFinder(key(k));

  Future<void> revealFinder(Finder f) async {
    for (var i = 0; i < 12 && f.hitTestable().evaluate().isEmpty; i++) {
      final lists = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .hitTestable();
      if (lists.evaluate().isEmpty) break;
      await tester.drag(lists.last, const Offset(0, -250));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> enter(String k, String text) async {
    await reveal(k);
    if (key(k).evaluate().isEmpty) {
      _missing.add('enter $k');
      return;
    }
    await tester.enterText(key(k), text);
  }

  Future<void> tapFinder(
    Finder f,
    String label, {
    int index = 0,
    int ms = 700,
  }) async {
    if (f.evaluate().length <= index) {
      _missing.add('tap $label');
      return;
    }
    await tester.tap(f.at(index), warnIfMissed: false);
    await pumpFor(ms);
  }

  void push(Widget page) =>
      nav.push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> popToRoot() async {
    nav.popUntil((r) => r.isFirst);
    await pumpFor(800);
  }

  /// tap() may have dragged the page while hunting for its target.
  Future<void> toTop() async {
    for (final e in find.byType(Scrollable).evaluate()) {
      final st = (e as StatefulElement).state as ScrollableState;
      if (st.position.pixels != 0) st.position.jumpTo(0);
    }
    await pumpFor(300);
  }

  /// [part]: a later part of a scrolled page, whose end may well look
  /// the same on two visits; only first parts must differ.
  Future<void> shotOnce(String name, {bool part = false}) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      // Mascot images decode on real I/O, which fake time cannot advance.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final file = '${(++_n).toString().padLeft(3, '0')}_$name.png';
    await tester.runAsync(() async {
      final image = await render.toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final bytes = png!.buffer.asUint8List();
      final hash = md5.convert(bytes).toString();
      final earlier = _hashes[hash];
      if (earlier != null && !part) _repeats.add('$file = $earlier');
      _hashes[hash] = file;
      File('$_dir/$file').writeAsBytesSync(bytes);
    });
  }

  /// A long page is shot in parts: scroll by most of a screen until the
  /// end (at most four parts).
  Future<void> shot(String name) async {
    await shotOnce(name);
    for (var part = 2; part <= 4; part++) {
      final lists = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .hitTestable();
      if (lists.evaluate().isEmpty) return;
      final pos = tester.state<ScrollableState>(lists.last).position;
      if (pos.pixels >= pos.maxScrollExtent - 4) break;
      pos.jumpTo(
        math.min(pos.maxScrollExtent, pos.pixels + pos.viewportDimension * 0.8),
      );
      await shotOnce('$name-$part', part: true);
    }
    await toTop();
  }

  void finish() {
    // ignore: avoid_print
    print(
      'TOUR ${_width}px text ${_textScale.isEmpty ? 1 : _textScale} '
      '${_dark ? 'dark' : 'light'} $_lang: $_n shots, '
      '${_missing.length} missing, ${_repeats.length} repeats, '
      '${_overflows.length} overflows',
    );
    // ignore: avoid_print
    for (final line in [..._missing, ..._repeats, ..._overflows]) {
      // ignore: avoid_print
      print('TOUR $line');
    }
    expect(_missing, isEmpty, reason: 'steps whose target is gone');
    expect(_repeats, isEmpty, reason: 'shots identical to an earlier one');
  }
}

class _TourEar implements ClapListener {
  _TourEar({this.source = MeasurementSource.mock, this.granted = true});
  @override
  final MeasurementSource source;
  final bool granted;
  void Function(int ms)? _onClap;
  void clap(int ms) => _onClap?.call(ms);
  @override
  Future<bool> requestPermission() async => granted;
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
