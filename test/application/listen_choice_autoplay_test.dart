import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/learning/skill_graph.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';

import '../support/fake_clip_player.dart';

void main() {
  late FakeClipPlayer player;
  late ListenChoiceController c;
  int plays() => player.calls.where((call) => call == 'play').length;

  setUp(() {
    player = FakeClipPlayer()..end.complete();
    c = ListenChoiceController(
      player: player,
      newRound: (rng) => PitchPairRound(draftPitchLevels.first, rng),
      random: Random(1),
    );
  });

  Future<void> heardAndAnswered() async {
    await c.play();
    c.answer(0);
  }

  test('next(autoPlay) starts the new item as a counted listen', () async {
    await heardAndAnswered();
    await c.next(autoPlay: true);
    expect(c.index, 1);
    expect(c.plays[1], 1);
    expect(c.canAnswer, isTrue);
  });

  test('closing a round only stops a borrowed player', () async {
    await c.close();
    await c.close();
    expect(player.calls, ['stop']);
    expect(c.canPlay, isFalse);
  });

  test(
    'only completed playback counts, including retries and replays',
    () async {
      player.playFailure = StateError('failed to load');
      await c.play();
      expect(c.plays.first, 0);
      expect(c.canAnswer, isFalse);

      player.playFailure = null;
      player.end = Completer<void>();
      final retry = c.play();
      await Future<void>.delayed(Duration.zero);
      expect(c.plays.first, 0);
      player.end.complete();
      await retry;
      expect(c.plays.first, 1);
      expect(c.canAnswer, isTrue);

      player.end = Completer<void>();
      final replay = c.play();
      await Future<void>.delayed(Duration.zero);
      player.end.completeError(StateError('stopped before the end'));
      await replay;
      expect(c.plays.first, 1);
      expect(c.canAnswer, isTrue, reason: 'the earlier listen remains valid');
    },
  );

  test(
    'backgrounding a listen restores its count and ignores late success',
    () async {
      final oldEnd = player.end = Completer<void>();
      final pending = c.play();
      await Future<void>.delayed(Duration.zero);
      c.setAudioActive(false);
      expect(c.plays.first, 0);
      expect(c.canPlay, isFalse);
      expect(c.canAnswer, isFalse);
      expect(player.calls, ['play', 'stop']);
      c.setAudioActive(true);
      expect(c.canPlay, isTrue);
      expect(plays(), 1, reason: 'no automatic restart');

      player.end = Completer<void>();
      final retry = c.play();
      await Future<void>.delayed(Duration.zero);
      oldEnd.complete();
      await pending;
      expect(c.canAnswer, isFalse);
      player.end.complete();
      await retry;
      expect(c.canAnswer, isTrue);
      expect(c.plays.first, 1);
    },
  );

  test('cutting an uncounted replay keeps the completed answer', () async {
    await heardAndAnswered();
    player.end = Completer<void>();
    final replay = c.replayAfterAnswer();
    await Future<void>.delayed(Duration.zero);
    c.setAudioActive(false);
    player.end.complete();
    await replay;
    expect(c.extraPlaying, isFalse);
    expect(c.phase, ListenChoicePhase.feedback);
    expect(c.answers.first, 0);
    expect(c.plays.first, 1);
  });

  test('a replay still sounding does not block the new item', () async {
    await heardAndAnswered();
    final replayEnd = player.end = Completer();
    final replay = c.replayAfterAnswer();
    await Future<void>.delayed(Duration.zero);
    player.end = Completer()..complete();
    await c.next(autoPlay: true);
    expect(c.plays[1], 1);
    expect(c.extraPlaying, isFalse);
    expect(c.canAnswer, isTrue);
    // The cut replay ending late changes nothing.
    replayEnd.complete();
    await replay;
    expect(c.canAnswer, isTrue);
  });

  test('an older 4-question round passes the package, not free practice', () {
    final level = draftPitchLevels.first;
    final round = PitchComparisonRound.generate(level, Random(2), count: 4);
    final result = PitchComparisonOutcome(
      round: round,
      answers: [
        for (final (i, item) in round.items.indexed)
          i == 0
              ? (item.correct == PitchAnswer.first
                    ? PitchAnswer.second
                    : PitchAnswer.first)
              : item.correct,
      ],
      plays: List.filled(4, 1),
    ).toResult(sessionId: 'short-round', createdAt: DateTime.utc(2026, 12, 3));
    final exercise = PitchComparisonMeasuredExercise(level);
    expect(exercise.cohort.matches(result), isTrue);
    expect(exercise.isClean(result), isTrue);
    expect(comparableResults([result], exercise), isEmpty);
    expect(
      SkillStatusEvaluator.exerciseState(exercise, [result]),
      MasteryState.notMeasured,
    );
  });

  test('a package round now has the free round\'s 8 items and 7/8 rule', () {
    final level = draftPitchLevels.first;
    final round = PitchPairRound(level, Random(2));
    expect(round.length, PitchComparisonRound.itemCount);
    final result = round.toResult(
      [
        1 - round.correctOf(0),
        1 - round.correctOf(1),
        for (var i = 2; i < round.length; i++) round.correctOf(i),
      ],
      List.filled(round.length, 1),
      sessionId: 'two-wrong',
      createdAt: DateTime.utc(2026, 12, 9),
    );
    // Two wrong of eight: below 7/8, not clean.
    expect(PitchComparisonMeasuredExercise(level).isClean(result), isFalse);
  });

  test('the last item only finishes the round', () async {
    while (c.index < c.round.length - 1) {
      await heardAndAnswered();
      await c.next();
    }
    await heardAndAnswered();
    final before = plays();
    await c.next(autoPlay: true);
    expect(c.phase, ListenChoicePhase.finished);
    expect(plays(), before);
  });
}
