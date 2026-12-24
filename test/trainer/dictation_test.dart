import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/features/rhythm_imitation/jelly_scene.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/clap_rhythm.dart';
import 'package:resonia/trainer/koro/dictation.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import '../support/fake_clip_player.dart';
import 'trainer_app_test.dart' show app, memoryStore, settle;

/// Lets the page finish bringing the options in: one frame starts the
/// scroll, the next one ends it.
Future<void> scrolled(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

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
    expect(find.textContaining('Seviye 1/'), findsOneWidget);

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

  testWidgets('melodic dictation rejects a late end after backgrounding', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    final player = FakeClipPlayer();
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MelodicDictationScreen(random: math.Random(5), player: player),
      ),
    );
    await settle(tester);
    final play = find.byKey(const Key('dictation_play'));
    final undo = find.byKey(const Key('dictation_undo'));
    final piano = find.byKey(const Key('dictation_piano'));
    Future<void> tapFirstNote() async {
      // On this low window the keys can lie under the button.
      await tester.ensureVisible(piano);
      await tester.pump();
      final box = tester.getRect(piano);
      await tester.tapAt(Offset(box.left + box.width / 14, box.bottom - 12));
      await tester.pump();
    }

    await tapFirstNote();
    expect(undo, findsNothing);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pump();
    expect(player.calls, ['play']);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    player.end.complete();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tapFirstNote();
    expect(undo, findsNothing);
    expect(player.calls, ['play', 'stop']);

    player.end = Completer<void>();
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pump();
    player.end.complete();
    await tester.pump();
    await tapFirstNote();
    expect(undo, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(player.calls.last, 'close');
  });

  testWidgets('rhythmic dictation requires a completed listen in audio mode', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    final player = FakeClipPlayer();
    final q = rhythmDictationQuestion(math.Random(9), 0);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RhythmDictationScreen(random: math.Random(9), player: player),
      ),
    );
    await settle(tester);
    final answer = find.byKey(Key('rhythm_option_${q.answer}'));
    final play = find.byKey(const Key('rhythm_dictation_play'));
    final next = find.byKey(const Key('rhythm_dictation_next'));
    await tester.tap(answer);
    await tester.pump();
    expect(next, findsNothing);

    await tester.tap(play);
    await tester.pump();
    await scrolled(tester);
    player.end.completeError(StateError('Interrupted'));
    await tester.pump();
    await tester.tap(answer);
    await tester.pump();
    expect(next, findsNothing);
    expect(player.calls, ['play', 'stop']);

    player.end = Completer<void>();
    await tester.tap(play);
    await tester.pump();
    // The page brings the options in while the rhythm plays.
    await scrolled(tester);
    player.end.complete();
    await tester.pump();
    await tester.tap(answer);
    await tester.pump();
    expect(next, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(player.calls.last, 'close');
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
    expect(find.byType(RhythmBlocks), findsNWidgets(q.options.length));
    await tester.tap(find.byKey(Key('rhythm_option_${q.answer}')));
    await tester.pump();
    expect(find.text('Doğru duydun'), findsOneWidget);
    expect(find.byKey(const Key('rhythm_dictation_next')), findsOneWidget);
    expect(clapRhythmsEasyToHard, isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  Future<void> openDictation(
    WidgetTester tester,
    TrainerStore store, {
    FakeClipPlayer? player,
  }) async {
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    Navigator.of(tester.element(find.byType(HomeShell))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RhythmDictationScreen(random: math.Random(9), player: player),
      ),
    );
    await settle(tester);
  }

  JellyScene scene(WidgetTester tester) =>
      tester.widget<JellyScene>(find.byType(JellyScene));

  testWidgets('the stage hides the rhythm until the answer', (tester) async {
    final semantics = tester.ensureSemantics();
    final player = FakeClipPlayer();
    final q = rhythmDictationQuestion(math.Random(9), 0);
    await openDictation(
      tester,
      memoryStore({'onboardingDone': true, 'setupDone': true}),
      player: player,
    );
    expect(scene(tester).hidden, isTrue);
    await tester.tap(find.byKey(const Key('rhythm_dictation_play')));
    await tester.pump();
    expect(scene(tester).hidden, isTrue);
    expect(find.bySemanticsLabel('Ritim gizli'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Referans')), findsNothing);
    await scrolled(tester);
    player.end.complete();
    await tester.pump();
    final wrong = (q.answer + 1) % q.options.length;
    await tester.tap(find.byKey(Key('rhythm_option_$wrong')));
    await tester.pump();
    final letter = String.fromCharCode(65 + q.answer);
    expect(find.text('Çalan $letter idi'), findsOneWidget);
    expect(scene(tester).hidden, isFalse);
    expect(scene(tester).onsetsMs, q.played.onsetsMs);

    // Answered: every option can be heard, and the stage follows it.
    player.end = Completer<void>();
    await tester.tap(find.byKey(Key('rhythm_option_$wrong')));
    await tester.pump();
    expect(player.calls, ['play', 'play']);
    expect(scene(tester).onsetsMs, q.options[wrong].onsetsMs);
    expect(scene(tester).mode, JellyMode.listening);
    expect(scene(tester).started, isTrue);
    expect(scene(tester).leadInMs, clapLeadInMs);
    // The first one again: the other stops, and its end is not taken for it.
    await tester.tap(find.byKey(const Key('rhythm_dictation_play')));
    await tester.pump();
    expect(player.calls, ['play', 'play', 'stop', 'play']);
    expect(scene(tester).onsetsMs, q.played.onsetsMs);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets('four right answers in a row open the next level and say so', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    // The screen's own draws, in order.
    final copy = math.Random(9);
    await openDictation(tester, store);
    for (var n = 1; n <= rhythmDictationStreakToLevel; n++) {
      final q = rhythmDictationQuestion(copy, 0);
      expect(
        find.text('Üst üste ${n - 1}/$rhythmDictationStreakToLevel'),
        findsOneWidget,
      );
      final right = find.byKey(Key('rhythm_option_${q.answer}'));
      await tester.ensureVisible(right);
      await tester.tap(right);
      await tester.pump();
      if (n < rhythmDictationStreakToLevel) {
        expect(store.answers[rhythmDictationKey], isNull);
        await tester.tap(find.byKey(const Key('rhythm_dictation_next')));
        await tester.pump();
      }
    }
    expect(find.textContaining('Seviye 2 açıldı'), findsOneWidget);
    expect(store.answers[rhythmDictationKey], 1);
    await tester.tap(find.byKey(const Key('rhythm_dictation_next')));
    await tester.pump();
    expect(find.text('Seviye 2/$rhythmDictationLevels'), findsOneWidget);
    expect(
      find.text('Üst üste 0/$rhythmDictationStreakToLevel'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
