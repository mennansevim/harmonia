import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/infrastructure/audio/tone_clip.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';

import '../support/fake_clip_player.dart';
import '../support/tour_fonts.dart';

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Widget _host(Widget page) => MaterialApp(home: page);
Widget _appFontHost(Widget page) => MaterialApp(
  theme: ThemeData(fontFamily: 'Inter'),
  home: page,
);

void main() {
  for (final (kind, exerciseId, listenKey) in [
    (PackageTaskKind.melodicDictation, 'draft-dictation-3', 'dictation_listen'),
    (
      PackageTaskKind.rhythmDictation,
      draftRhythmDictationB1.exerciseId,
      'rhythm_dictation_listen',
    ),
  ]) {
    testWidgets('package closes the owned ${kind.name} player on exit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.reset);
      final player = FakeClipPlayer();
      final history = InMemoryResultHistory();
      packagePlayerOverride = () => player;
      addTearDown(() => packagePlayerOverride = null);
      await tester.pumpWidget(
        _host(
          packageExercise(
            PackageTask(kind, exerciseId),
            title: 'Dikte',
            history: history,
          ),
        ),
      );
      await _tap(tester, listenKey);
      expect(player.calls, ['play']);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(player.calls, ['play', 'close']);
      player.end.complete();
      await tester.pumpAndSettle();
      expect(await history.load(), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  for (final melodic in [true, false]) {
    testWidgets(
      '${melodic ? 'melody' : 'rhythm'} ignores a late listen after backgrounding',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        addTearDown(tester.view.reset);
        final binding = tester.binding;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        final player = FakeClipPlayer();
        final level = melodicDictationLevels.last;
        await tester.pumpWidget(
          _host(
            melodic
                ? MelodicDictationPage(
                    level: level,
                    title: 'Ezgi diktesi',
                    player: player,
                    isClean: MelodicDictationMeasuredExercise(level).isClean,
                  )
                : RhythmDictationPage(
                    level: draftRhythmDictationB1,
                    title: 'Ritim diktesi',
                    player: player,
                    isClean: RhythmDictationMeasuredExercise(
                      draftRhythmDictationB1,
                    ).isClean,
                  ),
          ),
        );
        final keyPrefix = melodic ? 'dictation' : 'rhythm_dictation';
        bool canAnswer() => melodic
            ? tester
                      .widget<PianoAnswer>(
                        find.byKey(const Key('dictation_piano')),
                      )
                      .onTap !=
                  null
            : tester
                      .widget<GestureDetector>(
                        find.byKey(const Key('rhythm_dictation_option_0')),
                      )
                      .onTap !=
                  null;
        await _tap(tester, '${keyPrefix}_listen');
        final oldEnd = player.end;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await tester.pump();
        expect(player.calls, ['play', 'stop']);
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.byKey(Key('${keyPrefix}_listen_failed')), findsOneWidget);
        expect(canAnswer(), isFalse);

        player.end = Completer<void>();
        await _tap(tester, '${keyPrefix}_listen');
        oldEnd.complete();
        await tester.pumpAndSettle();
        expect(canAnswer(), isFalse);
        player.end.complete();
        await tester.pumpAndSettle();
        expect(canAnswer(), isTrue);
        if (melodic) expect(find.textContaining('1 hak kaldı'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(player.calls, ['play', 'stop', 'play', 'stop']);
      },
    );
  }

  testWidgets('melodic dictation: first note locked, aligned marks, one '
      'result after four melodies', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final level = melodicDictationLevels.first; // 3 notes
    final history = InMemoryResultHistory();
    final player = FakeClipPlayer()..end.complete();
    // The same seed the page uses: the test knows every melody.
    final round = MelodicDictationRound.generate(level, Random(5));
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          player: player,
          history: history,
          isClean: MelodicDictationMeasuredExercise(level).isClean,
          random: Random(5),
        ),
      ),
    );
    expect(find.semantics.byLabel('1. nota: Do, verildi'), findsOne);
    for (var m = 0; m < 4; m++) {
      // Keys stay closed until the melody was heard.
      await _tap(tester, 'dictation_listen');
      final melody = round.melodies[m];
      // Melody 0 is written with its middle note skipped: aligned marks
      // show one missing note, the rest right.
      final notes = m == 0
          ? [melody.last, melody.last]
          : melody.skip(1).toList();
      for (final pc in notes) {
        // A white key, low on the key (below the black keys).
        final piano = tester.getRect(find.byKey(const Key('dictation_piano')));
        final w = piano.width / 7;
        final i = const [0, 2, 4, 5, 7, 9, 11].indexOf(pc);
        await tester.tapAt(
          Offset(piano.left + (i + 0.5) * w, piano.bottom - 20),
        );
        await tester.pumpAndSettle();
      }
      await _tap(tester, 'dictation_check');
      expect(find.byKey(const Key('dictation_feedback')), findsOneWidget);
      if (m == 0) {
        expect(find.text('2/3 nota doğru'), findsOneWidget);
        expect(find.textContaining('1 nota eksik.'), findsOneWidget);
      }
      if (m < 3) {
        expect(await history.load(), isEmpty, reason: 'nothing until done');
      }
      await _tap(tester, 'dictation_next');
    }
    final saved = await history.load();
    expect(saved, hasLength(1));
    final r = saved.single.result;
    expect(r.exerciseId, level.exerciseId);
    expect(r.measurements['total'], 4);
    expect(r.measurements['referencePlays'], 1);
    expect(find.byKey(const Key('dictation_score')), findsOneWidget);
  });

  testWidgets('Seviye 8+: degree answers score the same melody', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final level = melodicDictationLevels.firstWhere(
      (l) => l.exerciseId == 'draft-dictation-5',
    );
    expect(level.degreeAnswer, isTrue);
    expect(melodicDictationLevels.first.degreeAnswer, isFalse);
    final history = InMemoryResultHistory();
    final round = MelodicDictationRound.generate(level, Random(7));
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          player: FakeClipPlayer()..end.complete(),
          history: history,
          isClean: MelodicDictationMeasuredExercise(level).isClean,
          random: Random(7),
        ),
      ),
    );
    // Sing first: a prompt only.
    expect(find.byKey(const Key('dictation_sing_first')), findsOneWidget);
    await tester.tap(find.text('Derece (1–7)'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dictation_piano')), findsNothing);
    for (var m = 0; m < 4; m++) {
      await _tap(tester, 'dictation_listen');
      for (final pc in round.melodies[m].skip(1)) {
        final degree = melodicDictationMajor.indexOf(pc) + 1;
        await _tap(tester, 'dictation_degree_$degree');
      }
      await _tap(tester, 'dictation_check');
      expect(find.text('Hepsi doğru!'), findsOneWidget);
      await _tap(tester, 'dictation_next');
    }
    final r = (await history.load()).single.result;
    expect(r.measurements['correct'], 4);
    expect(r.contentVersion, 'draft-1');
  });

  testWidgets('melodic dictation with two listens stops at two', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final level = melodicDictationLevels.last;
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          player: FakeClipPlayer()..end.complete(),
          isClean: MelodicDictationMeasuredExercise(level).isClean,
          random: Random(1),
        ),
      ),
    );
    await _tap(tester, 'dictation_listen');
    await _tap(tester, 'dictation_listen');
    expect(find.textContaining('0 hak kaldı'), findsOneWidget);
  });

  testWidgets('Fa majör enables Si flat and both answer modes use its tonic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    const level = MelodicDictationLevel(
      exerciseId: 'transposed-test',
      notes: 6,
      degreeAnswer: true,
      contentVersion: 'draft-2',
      keys: [MelodicDictationKey.fMajor],
    );
    final round = MelodicDictationRound.generate(level, Random(5));
    final history = InMemoryResultHistory();
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          player: FakeClipPlayer()..end.complete(),
          history: history,
          random: Random(5),
          isClean: MelodicDictationMeasuredExercise(level).isClean,
        ),
      ),
    );
    expect(find.text('Fa majör'), findsOneWidget);
    final piano = find.byKey(const Key('dictation_piano'));
    final keys = tester.widget<PianoAnswer>(piano);
    expect(keys.enabled, {5, 7, 9, 10, 0, 2, 4});
    expect(keys.noteLabel!(10), 'Si♭');
    await _tap(tester, 'dictation_listen');
    // Touch the black key between La and Si in the piano's upper row.
    final rect = tester.getRect(piano);
    await tester.tapAt(Offset(rect.left + 6 * rect.width / 7, rect.top + 25));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('2. nota: Si♭'), findsOne);
    await _tap(tester, 'dictation_undo');
    await tester.tap(find.text('Derece (1–7)'));
    await tester.pumpAndSettle();
    for (final (i, melody) in round.melodies.indexed) {
      if (i > 0) await _tap(tester, 'dictation_listen');
      for (final offset in melody.skip(1)) {
        final degree = round.key.scale.indexOf(offset) + 1;
        await _tap(tester, 'dictation_degree_$degree');
      }
      await _tap(tester, 'dictation_check');
      expect(find.text('Hepsi doğru!'), findsOneWidget);
      await _tap(tester, 'dictation_next');
    }
    final result = (await history.load()).single.result;
    expect(result.target['key'], 'F');
    expect(result.measurements['correct'], 4);
  });

  testWidgets('melody answers and listen budget wait for completed audio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final level = melodicDictationLevels.last;
    final player = FakeClipPlayer();
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          player: player,
          isClean: MelodicDictationMeasuredExercise(level).isClean,
        ),
      ),
    );
    await tester.tap(find.text('Derece (1–7)'));
    await tester.pumpAndSettle();
    await _tap(tester, 'dictation_listen');
    expect(find.text('Çalıyor…'), findsOneWidget);
    await _tap(tester, 'dictation_listen');
    expect(player.calls, ['play']);
    await tester.tap(
      find.byKey(const Key('dictation_degree_2')),
      warnIfMissed: false,
    );
    expect(player.calls, ['play']);

    player.end.completeError(StateError('playback stopped'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dictation_listen_failed')), findsOneWidget);
    expect(find.textContaining('2 hak kaldı'), findsOneWidget);

    player.end = Completer<void>();
    await _tap(tester, 'dictation_listen');
    player.end.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dictation_listen_failed')), findsNothing);
    expect(find.textContaining('1 hak kaldı'), findsOneWidget);
    await _tap(tester, 'dictation_degree_2');
    expect(player.calls, ['play', 'play', 'play']);
  });

  for (final (size, scale) in const [
    (Size(320, 640), 1.0),
    (Size(320, 640), 2.0),
    (Size(390, 844), 1.0),
  ]) {
    Future<void> phone(WidgetTester tester) async {
      // Real widths: the test font is wider and would wrap the labels.
      await tester.runAsync(loadTourFonts);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    Future<void> compare(WidgetTester tester, FakeClipPlayer player) async {
      final before = player.calls.length;
      for (final (i, side) in ['chosen', 'correct'].indexed) {
        final f = find.byKey(Key('compare_$side'));
        // With large text the result comes first; the two lie under it.
        if (scale > 1) {
          await tester.ensureVisible(f);
          await tester.pumpAndSettle();
        }
        final r = tester.getRect(f);
        expect(r.bottom, lessThanOrEqualTo(size.height), reason: 'on screen');
        expect(r.height, greaterThanOrEqualTo(48));
        await tester.tap(f);
        await tester.pumpAndSettle();
        expect(player.calls.length, before + i + 1);
      }
      expect(tester.takeException(), isNull);
    }

    testWidgets('a wrong melody is compared, uncounted: $size x$scale', (
      tester,
    ) async {
      await phone(tester);
      final level = melodicDictationLevels.last; // two listens
      final round = MelodicDictationRound.generate(level, Random(5));
      final player = FakeClipPlayer()..end.complete();
      await tester.pumpWidget(
        _appFontHost(
          MelodicDictationPage(
            level: level,
            title: 'Ezgi diktesi',
            player: player,
            isClean: MelodicDictationMeasuredExercise(level).isClean,
            random: Random(5),
          ),
        ),
      );
      final degrees = find.textContaining('Derece');
      await tester.ensureVisible(degrees);
      await tester.tap(degrees);
      await tester.pumpAndSettle();
      await _tap(tester, 'dictation_listen');
      expect(find.byKey(const Key('compare_chosen')), findsNothing);
      // The first note every time: never the melody.
      for (var i = 1; i < round.melodies.first.length; i++) {
        await _tap(tester, 'dictation_degree_1');
      }
      final bar = tester.getRect(find.byKey(const Key('dictation_listen'))).top;
      await _tap(tester, 'dictation_check');
      if (scale == 1) {
        expect(
          tester.getRect(find.byKey(const Key('dictation_next'))).top,
          bar,
          reason: 'the bar does not move',
        );
      }
      await compare(tester, player);
      // A comparison left running is cut by the next melody.
      player.end = Completer<void>();
      await tester.tap(find.byKey(const Key('compare_chosen')));
      await tester.pump();
      await _tap(tester, 'dictation_next');
      expect(player.calls.last, 'stop');
      expect(find.textContaining('2 hak kaldı'), findsOneWidget);
      player.end.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('2 hak kaldı'), findsOneWidget);
    });

    testWidgets('a wrong rhythm is compared, uncounted: $size x$scale', (
      tester,
    ) async {
      await phone(tester);
      const level = draftRhythmDictationB1;
      final history = InMemoryResultHistory();
      final round = RhythmDictationRound.generate(level, Random(3));
      final player = FakeClipPlayer()..end.complete();
      await tester.pumpWidget(
        _appFontHost(
          RhythmDictationPage(
            level: level,
            title: 'Ritim diktesi',
            player: player,
            history: history,
            isClean: RhythmDictationMeasuredExercise(level).isClean,
            random: Random(3),
          ),
        ),
      );
      for (final (i, item) in round.items.indexed) {
        await _tap(tester, 'rhythm_dictation_listen');
        final pick = i == 0 ? (item.answerIndex + 1) % 3 : item.answerIndex;
        await _tap(tester, 'rhythm_dictation_option_$pick');
        if (i == 0) {
          await compare(tester, player);
        } else {
          expect(find.byKey(const Key('compare_chosen')), findsNothing);
        }
        await _tap(tester, 'rhythm_dictation_next');
      }
      final r = (await history.load()).single.result;
      expect(r.measurements['referencePlays'], 1);
      expect(r.measurements['correct'], 5);
    });
  }

  testWidgets('rhythm dictation B1: pick from three, recorded at the end', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    const level = draftRhythmDictationB1;
    final history = InMemoryResultHistory();
    final round = RhythmDictationRound.generate(level, Random(3));
    await tester.pumpWidget(
      _host(
        RhythmDictationPage(
          level: level,
          title: 'Ritim diktesi',
          player: FakeClipPlayer()..end.complete(),
          history: history,
          isClean: RhythmDictationMeasuredExercise(level).isClean,
          random: Random(3),
        ),
      ),
    );
    for (final (i, item) in round.items.indexed) {
      await _tap(tester, 'rhythm_dictation_listen');
      // One wrong answer: still 5 of 6.
      final pick = i == 0 ? (item.answerIndex + 1) % 3 : item.answerIndex;
      await _tap(tester, 'rhythm_dictation_option_$pick');
      await _tap(tester, 'rhythm_dictation_next');
    }
    final r = (await history.load()).single.result;
    expect(r.measurements['correct'], 5);
    expect(RhythmDictationMeasuredExercise(level).isClean(r), isTrue);
  });

  testWidgets('rhythm dictation B2: a box that does not fit stays out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    const level = draftRhythmDictationB2;
    final history = InMemoryResultHistory();
    final round = RhythmDictationRound.generate(level, Random(2));
    await tester.pumpWidget(
      _host(
        RhythmDictationPage(
          level: level,
          title: 'Ritim diktesi',
          player: FakeClipPlayer()..end.complete(),
          history: history,
          isClean: RhythmDictationMeasuredExercise(level).isClean,
          random: Random(2),
        ),
      ),
    );
    for (final item in round.items) {
      await _tap(tester, 'rhythm_dictation_listen');
      for (final b in item.measure) {
        await _tap(tester, 'rhythm_box_${b.name}');
      }
      // The measure is full: a half note no longer fits.
      final half = tester.widget<ActionChip>(
        find.byKey(const Key('rhythm_box_half')),
      );
      expect(half.onPressed, isNull);
      await _tap(tester, 'rhythm_dictation_check');
      expect(find.text('Doğru!'), findsOneWidget);
      await _tap(tester, 'rhythm_dictation_next');
    }
    final r = (await history.load()).single.result;
    expect(r.measurements['correct'], 4);
    expect(r.target['mode'], 'build');
  });

  for (final level in [draftRhythmDictationB1, draftRhythmDictationB2]) {
    testWidgets('rhythm ${level.mode.name} waits for the full measure', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      addTearDown(tester.view.reset);
      final player = FakeClipPlayer();
      await tester.pumpWidget(
        _host(
          RhythmDictationPage(
            level: level,
            title: 'Ritim diktesi',
            player: player,
            isClean: RhythmDictationMeasuredExercise(level).isClean,
          ),
        ),
      );
      bool canAnswer() => level.mode == RhythmDictationMode.build
          ? tester
                    .widget<ActionChip>(
                      find.byKey(const Key('rhythm_box_half')),
                    )
                    .onPressed !=
                null
          : tester
                    .widget<GestureDetector>(
                      find.byKey(const Key('rhythm_dictation_option_0')),
                    )
                    .onTap !=
                null;

      expect(canAnswer(), isFalse);
      await _tap(tester, 'rhythm_dictation_listen');
      expect(canAnswer(), isFalse);
      await _tap(tester, 'rhythm_dictation_listen');
      expect(player.calls, ['play']);
      player.end.completeError(StateError('playback stopped'));
      await tester.pumpAndSettle();
      expect(canAnswer(), isFalse);
      expect(
        find.byKey(const Key('rhythm_dictation_listen_failed')),
        findsOneWidget,
      );

      player.end = Completer<void>();
      await _tap(tester, 'rhythm_dictation_listen');
      player.end.complete();
      await tester.pumpAndSettle();
      expect(canAnswer(), isTrue);
      expect(
        find.byKey(const Key('rhythm_dictation_listen_failed')),
        findsNothing,
      );
    });
  }

  Future<void> pumpMelodic(
    WidgetTester tester,
    FakeClipPlayer player,
    ToneRenderer tones,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final level = melodicDictationLevels.last;
    await tester.pumpWidget(
      _host(
        MelodicDictationPage(
          level: level,
          title: 'Ezgi diktesi',
          tones: tones,
          player: player,
          isClean: MelodicDictationMeasuredExercise(level).isClean,
        ),
      ),
    );
  }

  testWidgets('melody: a sound still being made never starts after leaving '
      'the app, and is no listen', (tester) async {
    final player = FakeClipPlayer();
    final made = Completer<List<int>?>();
    await pumpMelodic(tester, player, (_) => made.future);
    await _tap(tester, 'dictation_listen');
    expect(player.calls, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    made.complete(List.filled(100, 0));
    await tester.pumpAndSettle();
    expect(player.calls, isNot(contains('play')));
    expect(find.byKey(const Key('dictation_listen_failed')), findsOneWidget);
  });

  testWidgets('melody: quick key taps sound only the last key', (tester) async {
    final player = FakeClipPlayer();
    final asked = <ToneClip>[];
    final making = <Completer<List<int>?>>[];
    await pumpMelodic(tester, player, (clip) {
      asked.add(clip);
      making.add(Completer());
      return making.last.future;
    });
    await _tap(tester, 'dictation_listen');
    making.last.complete(List.filled(100, 0));
    player.end.complete();
    await tester.pumpAndSettle();
    player.calls.clear();
    final piano = tester.widget<PianoAnswer>(
      find.byKey(const Key('dictation_piano')),
    );
    piano.onTap!(0);
    await tester.pump();
    tester.widget<PianoAnswer>(find.byKey(const Key('dictation_piano'))).onTap!(
      4,
    );
    expect(asked, hasLength(3));
    // The first key's sound is ready last: it must stay silent.
    making[2].complete(List.filled(300, 0));
    await tester.pump();
    making[1].complete(List.filled(200, 0));
    await tester.pumpAndSettle();
    expect(player.calls, ['play']);
    expect(player.lastBytes, 300);
  });
}
