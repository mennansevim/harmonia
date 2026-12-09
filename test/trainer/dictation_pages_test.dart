import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/perception/melodic_dictation.dart';
import 'package:resonia/domain/perception/rhythm_dictation.dart';
import 'package:resonia/trainer/learn/dictation_pages.dart';

import '../support/fake_clip_player.dart';

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Widget _host(Widget page) => MaterialApp(home: page);

void main() {
  testWidgets('melodic dictation: first note locked, aligned marks, one '
      'result after four melodies', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    addTearDown(tester.view.reset);
    final level = melodicDictationLevels.first; // 3 notes
    final history = InMemoryResultHistory();
    final player = FakeClipPlayer();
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
    expect(find.text('Do'), findsWidgets);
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
        expect(
          find.textContaining('2/3 nota doğru · 1 nota eksik'),
          findsOneWidget,
        );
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
          player: FakeClipPlayer(),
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
          player: FakeClipPlayer(),
          isClean: MelodicDictationMeasuredExercise(level).isClean,
          random: Random(1),
        ),
      ),
    );
    await _tap(tester, 'dictation_listen');
    await _tap(tester, 'dictation_listen');
    expect(find.textContaining('0 hak kaldı'), findsOneWidget);
  });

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
          player: FakeClipPlayer(),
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
          player: FakeClipPlayer(),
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
}
