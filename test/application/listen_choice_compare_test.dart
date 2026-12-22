import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/domain/perception/melodic_contour.dart';
import 'package:resonia/domain/perception/mixed_round.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/domain/perception/scale_choice.dart';
import 'package:resonia/domain/perception/scale_degree.dart';
import 'package:resonia/domain/perception/step_size.dart';

import '../support/fake_clip_player.dart';

/// After a wrong answer the learner hears their answer beside the right one.
void main() {
  final rounds =
      <
        String,
        (
          ListenChoiceRound Function(Random),
          int Function(ListenChoiceRound, int),
        )
      >{
        'pitch': (
          (r) => PitchPairRound(draftPitchLevels.first, r),
          (_, _) => 2,
        ),
        'meter': (MeterListenChoiceRound.new, (_, _) => 2),
        for (final l in draftContourLevels)
          l.exerciseId: (
            (r) => ContourChoiceRound(l, r),
            (_, _) => l.shapes.length,
          ),
        for (final l in [
          draftStepSizeLevel,
          draftIntervalSixDownLevel,
          draftIntervalTwelveMixedLevel,
        ])
          l.exerciseId: (
            (r) => StepSizeChoiceRound(l, r),
            (_, _) => l.steps.length,
          ),
        'degree': (
          (r) => ScaleDegreeChoiceRound(draftDegreeRegisterLevel, r),
          (_, _) => draftDegreeRegisterLevel.degrees.length,
        ),
        'scale': (
          (r) => ScaleChoiceChoiceRound(draftScaleRegisterLevel, r),
          (_, _) => draftScaleRegisterLevel.scales.length,
        ),
        'mixed': (
          (r) => MixedChoiceRound(draftMixedLevel, r),
          (round, i) => draftMixedLevel.optionCount(
            (round as MixedChoiceRound).kindOf(i),
          ),
        ),
      };
  for (final MapEntry(key: name, value: (make, count)) in rounds.entries) {
    test('$name: the right option is the item, every other one differs', () {
      final round = make(Random(3));
      // Two items are enough here: each renders every option's sound.
      for (final item in [0, round.length - 1]) {
        final heard = round.wavOf(item);
        for (var o = 0; o < count(round, item); o++) {
          expect(
            listEquals(round.wavAs(item, o), heard),
            o == round.correctOf(item),
            reason: 'item $item, option $o',
          );
        }
      }
    });
  }

  test('an interval keeps the first tone and the direction', () {
    for (final base in StepRegister.all.bases) {
      for (final from in StepSize.values) {
        for (final down in [false, true]) {
          final item = StepSizeItem(lowHz: base, step: from, down: down);
          for (final to in StepSize.values) {
            final (a, b) = stepSizeAs(item, to);
            expect(12 * (log(b / a) / ln2).abs(), closeTo(to.semitones, 1e-6));
            expect(b < a, down);
            expect(min(a, b), greaterThanOrEqualTo(79.99));
            expect(max(a, b), lessThanOrEqualTo(1200));
            if (a != item.firstHz) expect(b, item.secondHz);
          }
        }
      }
    }
  });

  test('a melody shape keeps the first note and has the asked shape', () {
    ContourShape shapeOf(List<double> hz) {
      final up = hz[1] > hz[0];
      final endsUp = hz.last > hz[hz.length - 2];
      return up
          ? (endsUp ? ContourShape.up : ContourShape.arch)
          : (endsUp ? ContourShape.valley : ContourShape.down);
    }

    for (final level in draftContourLevels) {
      for (var seed = 0; seed < 20; seed++) {
        for (final item in ContourRound.generate(level, Random(seed)).items) {
          for (final shape in level.shapes) {
            final hz = contourAs(level, item, shape);
            expect(hz.first, closeTo(item.hz.first, 1e-6));
            expect(shapeOf(hz), shape);
            expect(hz.every((f) => f >= 80 && f <= 1200), isTrue);
          }
        }
      }
    }
  });

  group('controller', () {
    late FakeClipPlayer player;
    late ListenChoiceController c;
    setUp(() {
      player = FakeClipPlayer()..end.complete();
      c = ListenChoiceController(
        player: player,
        newRound: (rng) => PitchPairRound(draftPitchLevels.first, rng),
        random: Random(1),
      );
    });
    Future<void> answer({required bool right}) async {
      await c.play();
      final correct = c.round.correctOf(c.index);
      c.answer(right ? correct : 1 - correct);
    }

    test('only a wrong answer compares; it is never a listen', () async {
      await answer(right: true);
      expect(c.canCompare, isFalse);
      await c.compare(CompareSide.chosen);
      expect(player.calls, ['play']);
      await c.next();
      await answer(right: false);
      expect(c.canCompare, isTrue);
      await c.compare(CompareSide.chosen);
      await c.compare(CompareSide.correct);
      expect(player.calls.length, 4);
      expect(c.plays.take(2), [1, 1]);
      expect(c.correctCount, 1);
      expect(c.phase, ListenChoicePhase.feedback);
    });

    test('switching sides ignores the first sound ending late', () async {
      await answer(right: false);
      final first = player.end = Completer<void>();
      final a = c.compare(CompareSide.chosen);
      await Future<void>.delayed(Duration.zero);
      expect(c.comparing, CompareSide.chosen);
      final second = player.end = Completer<void>();
      final b = c.compare(CompareSide.correct);
      await Future<void>.delayed(Duration.zero);
      first.complete();
      await a;
      expect(c.comparing, CompareSide.correct);
      second.complete();
      await b;
      expect(c.comparing, isNull);
      expect(c.extraPlaying, isFalse);
    });

    test('moving on cuts the comparison and opens the next item', () async {
      await answer(right: false);
      player.end = Completer<void>();
      unawaited(c.compare(CompareSide.chosen));
      await Future<void>.delayed(Duration.zero);
      await c.next();
      expect(player.calls.last, 'stop');
      expect(c.comparing, isNull);
      expect(c.canPlay, isTrue);
    });

    test('the background stops it', () async {
      await answer(right: false);
      player.end = Completer<void>();
      unawaited(c.compare(CompareSide.chosen));
      await Future<void>.delayed(Duration.zero);
      c.setAudioActive(false);
      expect(c.comparing, isNull);
      expect(player.calls.last, 'stop');
    });

    group('on the result', () {
      /// The first question wrong, the others right.
      Future<void> finish() async {
        for (var i = 0; i < c.round.length; i++) {
          await answer(right: i != 0);
          await c.next();
        }
        expect(c.phase, ListenChoicePhase.finished);
      }

      test('a missed question plays both ways, the round stays', () async {
        expect(c.missedItems, isEmpty, reason: 'nothing before the end');
        await finish();
        expect(c.missedItems, [0]);
        final before = c.result;
        final plays = [...c.plays];
        final n = player.calls.length;
        await c.compareMiss(0, CompareSide.chosen);
        final chosenBytes = player.lastBytes;
        await c.compareMiss(0, CompareSide.correct);
        expect(player.calls.length, n + 2);
        expect(chosenBytes, isPositive);
        // A question answered right has nothing to compare.
        await c.compareMiss(1, CompareSide.correct);
        expect(player.calls.length, n + 2);
        expect(c.result, same(before));
        expect(c.plays, plays);
        expect(c.correctCount, c.round.length - 1);
      });

      test('a new round cuts its sound and can be heard at once', () async {
        await finish();
        player.end = Completer<void>();
        unawaited(c.compareMiss(0, CompareSide.chosen));
        await Future<void>.delayed(Duration.zero);
        expect(c.comparing, CompareSide.chosen);
        c.restart();
        expect(player.calls.last, 'stop');
        expect(c.comparing, isNull);
        expect(c.canPlay, isTrue);
        expect(c.missedItems, isEmpty);
      });

      test('leaving cuts it too', () async {
        await finish();
        player.end = Completer<void>();
        unawaited(c.compareMiss(0, CompareSide.correct));
        await Future<void>.delayed(Duration.zero);
        await c.close();
        expect(player.calls.last, 'stop');
      });
    });
  });
}
