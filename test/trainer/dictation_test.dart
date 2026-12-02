import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/dictation.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

void main() {
  test('dictation melodies start on Do and stay diatonic in one octave', () {
    final random = math.Random(7);
    const major = {0, 2, 4, 5, 7, 9, 11};
    for (final length in melodicDictationLengths) {
      for (var i = 0; i < 50; i++) {
        final m = dictationMelody(random, length);
        expect(m, hasLength(length));
        expect(m.first, 0);
        expect(m.every(major.contains), isTrue);
        for (var k = 1; k < m.length; k++) {
          expect(m[k], isNot(m[k - 1]), reason: 'no straight repeat');
        }
      }
    }
  });

  test('marks compare slot by slot; missing slots are wrong', () {
    expect(dictationMarks([0, 4, 7], [0, 4, 5]), [true, true, false]);
    expect(dictationMarks([0], [0, 2]), [true, false]);
  });

  test('rhythm options are distinct and the answer is one of them', () {
    final random = math.Random(2);
    for (var level = 0; level < rhythmDictationLevels; level++) {
      final q = rhythmDictationQuestion(random, level);
      expect(q.options.length, inInclusiveRange(2, 3));
      expect({
        for (final o in q.options) o.beats.join(','),
      }, hasLength(q.options.length));
      expect(q.options, contains(q.played));
    }
  });

  testWidgets('melodic dictation: a fully right answer opens the next level', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    // Same seed as the screen: the first melody is known in advance.
    final melody = dictationMelody(math.Random(5), melodicDictationLengths[0]);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => MelodicDictationScreen(random: math.Random(5)),
      ),
    );
    await settle(tester);
    expect(find.textContaining('SEVİYE 1/'), findsOneWidget);

    final piano = find.byKey(const Key('dictation_piano'));
    final box = tester.getRect(piano);
    const whites = [0, 2, 4, 5, 7, 9, 11];
    for (final pc in melody) {
      final i = whites.indexOf(pc);
      await tester.tapAt(
        Offset(box.left + box.width / 7 * (i + 0.5), box.bottom - 12),
      );
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('dictation_check')));
    await tester.pump();
    expect(find.text('Hepsi doğru!'), findsOneWidget);
    expect(store.answers[melodicDictationKey], 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('rhythmic dictation shows the right option after a pick', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    final q = rhythmDictationQuestion(math.Random(9), 0);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) => RhythmDictationScreen(random: math.Random(9)),
      ),
    );
    await settle(tester);
    expect(find.byType(RhythmDots), findsNWidgets(q.options.length));
    await tester.tap(find.byKey(Key('rhythm_option_${q.answer}')));
    await tester.pump();
    expect(find.text('Doğru!'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_dictation_next')), findsOneWidget);
    expect(clapRhythmsEasyToHard, isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
