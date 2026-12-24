import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/perception/mixed_round.dart';
import 'package:resonia/domain/perception/scale_degree.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/learn/package_flow.dart';

import '../support/fake_clip_player.dart';

/// Seviye 16–17 answer clock: 15 s per item, started once the item was
/// heard to its end; a timeout counts wrong and keeps the round measured.
void main() {
  setUp(() => Lang.en = false);

  testWidgets('the clock starts after the sound, not before', (tester) async {
    final player = FakeClipPlayer();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) => ScaleDegreeChoiceRound(draftDegreeTimedLevel, rng),
      random: Random(1),
    );
    addTearDown(c.dispose);
    expect(c.round.answerTime, const Duration(seconds: 15));
    final playing = c.play();
    await tester.pump(const Duration(seconds: 20));
    // Still sounding: no clock yet, nothing timed out.
    expect(c.deadline, isNull);
    expect(c.timedOut[0], isFalse);
    player.end.complete();
    await playing;
    expect(c.deadline, isNotNull);
    await tester.pump(const Duration(seconds: 14));
    expect(c.phase, ListenChoicePhase.answering);
    await tester.pump(const Duration(seconds: 1));
    expect(c.timedOut[0], isTrue);
    expect(c.phase, ListenChoicePhase.feedback);
    expect(c.canAnswer, isFalse);
  });

  testWidgets('answering in time stops the clock; one timeout still valid', (
    tester,
  ) async {
    final player = FakeClipPlayer()..end.complete();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) => ScaleDegreeChoiceRound(draftDegreeTimedLevel, rng),
      random: Random(2),
    );
    addTearDown(c.dispose);
    await c.play();
    await tester.pump(const Duration(seconds: 15));
    expect(c.timedOut[0], isTrue);
    await c.next();
    for (var i = 1; i < c.round.length; i++) {
      await c.play();
      await tester.pump(const Duration(seconds: 10));
      c.answer(c.round.correctOf(i));
      // The answer stopped the clock: waiting more changes nothing.
      await tester.pump(const Duration(seconds: 10));
      expect(c.timedOut[i], isFalse);
      await c.next();
    }
    final r = c.result!;
    expect(r.measurementStatus, MeasurementStatus.valid);
    expect(r.measurements['correct'], c.round.length - 1);
    expect(r.measurements['timedOut'], 1);
  });

  testWidgets('untimed rounds have no clock', (tester) async {
    final player = FakeClipPlayer()..end.complete();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) => MixedChoiceRound(draftMixedLevel, rng),
      random: Random(3),
    );
    addTearDown(c.dispose);
    expect(c.round.answerTime, isNull);
    await c.play();
    await tester.pump(const Duration(minutes: 1));
    expect(c.deadline, isNull);
    expect(c.canAnswer, isTrue);
  });

  testWidgets('the screen shows the clock and the timeout line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final player = FakeClipPlayer();
    packagePlayerOverride = () => player;
    addTearDown(() => packagePlayerOverride = null);
    await tester.pumpWidget(
      MaterialApp(
        home: packageExercise(
          const PackageTask(PackageTaskKind.scaleDegree, 'draft-degree-timed'),
          title: 'x',
          history: InMemoryResultHistory(),
        ),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('listen_play')));
    await tester.tap(find.byKey(const Key('listen_play')));
    await tester.pump();
    // The clock is shown full while the item still sounds.
    expect(find.byKey(const Key('listen_clock')), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('15 sn'), findsOneWidget);
    player.end.complete();
    // The stage is at rest and asks for no frames: the first pump ends the
    // sound, the second draws the clock's start.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10500));
    expect(find.text('5 sn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byKey(const Key('listen_timeout')), findsOneWidget);
    expect(find.textContaining('Süre doldu'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Leave the page so its timers and animations end.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the mixed round asks each kind its own question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    packagePlayerOverride = FakeClipPlayer.new;
    addTearDown(() => packagePlayerOverride = null);
    await tester.pumpWidget(
      MaterialApp(
        home: packageExercise(
          const PackageTask(PackageTaskKind.mixed, 'draft-mixed'),
          title: 'x',
          history: InMemoryResultHistory(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('listen_option_0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('answer time runs from the moment answers open to the answer', () async {
    var now = DateTime.utc(2026, 12, 4, 9);
    final player = FakeClipPlayer()..end.complete();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) => MixedChoiceRound(draftMixedLevel, rng),
      random: Random(4),
      clock: () => now,
    );
    for (var i = 0; i < c.round.length; i++) {
      await c.play();
      now = now.add(const Duration(seconds: 2));
      // Hearing it again before answering keeps the first opening time.
      await c.play();
      now = now.add(const Duration(seconds: 1));
      c.answer(c.round.correctOf(i));
      expect(c.answerMs[i], 3000);
      // Time after the answer is not counted.
      now = now.add(const Duration(seconds: 30));
      await c.next();
    }
    final r = c.result!;
    expect(r.measurements['answerMs'], List.filled(c.round.length, 3000));
    expect(r.measurements['totalAnswerMs'], 3000 * c.round.length);
    c.dispose();
  });

  testWidgets('a timed-out item counts its whole limit', (tester) async {
    final player = FakeClipPlayer()..end.complete();
    final c = ListenChoiceController(
      player: player,
      newRound: (rng) => ScaleDegreeChoiceRound(draftDegreeTimedLevel, rng),
      random: Random(5),
    );
    addTearDown(c.dispose);
    await c.play();
    await tester.pump(const Duration(seconds: 15));
    expect(c.answerMs[0], 15000);
  });
}
