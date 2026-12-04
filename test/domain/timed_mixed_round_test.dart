import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/learning/measured_exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/perception/mixed_round.dart';
import 'package:resonia/domain/perception/scale_choice.dart';
import 'package:resonia/domain/perception/scale_degree.dart';

final _at = DateTime.utc(2026, 12, 4);

/// Seviye 16–17 (design doc 2026-12-04 §5.2): timed rounds and the mixed
/// round.
void main() {
  group('timed outcome', () {
    test('a timed-out item is measured but wrong', () {
      final round = ScaleDegreeRound.generate(draftDegreeTimedLevel, Random(1));
      final n = round.items.length;
      final answers = <int?>[for (final i in round.items) i.degree];
      answers[0] = null;
      final out = ScaleDegreeOutcome(
        round: round,
        answers: answers,
        plays: List.filled(n, 1),
        timedOut: [true, for (var i = 1; i < n; i++) false],
      );
      expect(out.measured, isTrue);
      expect(out.correctCount, n - 1);
      final r = out.toResult(sessionId: 's', createdAt: _at);
      expect(r.measurementStatus, MeasurementStatus.valid);
      expect(r.measurements['timedOut'], 1);
      expect(r.target['secondsPerItem'], 15);
      // One timeout is still the one allowed mistake.
      expect(
        ScaleDegreeMeasuredExercise(draftDegreeTimedLevel).isClean(r),
        isTrue,
      );
    });

    test('an unanswered item without timeout stays unmeasured', () {
      final round = ScaleChoiceRound.generate(draftScaleTimedLevel, Random(2));
      final n = round.items.length;
      final out = ScaleChoiceOutcome(
        round: round,
        answers: [null, for (final i in round.items.skip(1)) i.scale],
        plays: List.filled(n, 1),
        timedOut: List.filled(n, false),
      );
      expect(out.measured, isFalse);
      expect(
        out.toResult(sessionId: 's', createdAt: _at).measurementStatus,
        MeasurementStatus.invalid,
      );
    });

    test('no timeout on an untimed level or an answered item', () {
      final untimed = ScaleDegreeRound.generate(
        draftDegreeAlteredLevel,
        Random(3),
      );
      final n = untimed.items.length;
      expect(
        () => ScaleDegreeOutcome(
          round: untimed,
          answers: List.filled(n, null),
          plays: List.filled(n, 1),
          timedOut: List.filled(n, true),
        ),
        throwsArgumentError,
      );
      final timed = ScaleDegreeRound.generate(draftDegreeTimedLevel, Random(3));
      expect(
        () => ScaleDegreeOutcome(
          round: timed,
          answers: [for (final i in timed.items) i.degree],
          plays: List.filled(n, 1),
          timedOut: [true, for (var i = 1; i < n; i++) false],
        ),
        throwsArgumentError,
      );
    });

    test('timed levels have their own exercise ids', () {
      expect(
        draftDegreeTimedLevel.exerciseId,
        isNot(draftDegreeAlteredLevel.exerciseId),
      );
      expect(draftDegreeTimedLevel.degrees, draftDegreeAlteredLevel.degrees);
      expect(draftScaleTimedLevel.scales, draftScaleNineLevel.scales);
    });
  });

  group('mixed round', () {
    test('six items, two of each kind, answers within each kind', () {
      for (var seed = 0; seed < 20; seed++) {
        final round = MixedRound.generate(draftMixedLevel, Random(seed));
        expect(round.items, hasLength(6));
        for (final k in MixedKind.values) {
          expect(round.items.where((i) => i.kind == k), hasLength(2));
        }
        for (var i = 0; i < 6; i++) {
          final c = round.correctOf(i);
          expect(c, greaterThanOrEqualTo(0));
          expect(c, lessThan(draftMixedLevel.optionCount(round.items[i].kind)));
        }
      }
    });

    test('5 of 6 is clean, 4 of 6 is not; the cohort matches', () {
      final round = MixedRound.generate(draftMixedTimedLevel, Random(4));
      ExerciseResult result(int wrong) {
        final answers = <int?>[for (var i = 0; i < 6; i++) round.correctOf(i)];
        final timedOut = List.filled(6, false);
        for (var i = 0; i < wrong; i++) {
          answers[i] = null;
          timedOut[i] = true;
        }
        return MixedOutcome(
          round: round,
          answers: answers,
          plays: List.filled(6, 1),
          timedOut: timedOut,
        ).toResult(sessionId: 's', createdAt: _at);
      }

      final m = MixedMeasuredExercise(draftMixedTimedLevel);
      final one = result(1);
      expect(one.measurementStatus, MeasurementStatus.valid);
      expect(one.measurements['timedOut'], 1);
      expect(one.target['kinds'], hasLength(6));
      expect(m.isClean(one), isTrue);
      expect(m.cohort.matches(one), isTrue);
      expect(m.isClean(result(2)), isFalse);
    });

    test('an answer outside its kind is refused', () {
      final round = MixedRound.generate(draftMixedLevel, Random(5));
      final i = round.items.indexWhere((x) => x.kind == MixedKind.scale);
      final answers = <int?>[for (var j = 0; j < 6; j++) round.correctOf(j)];
      answers[i] = draftMixedLevel.optionCount(MixedKind.scale);
      expect(
        () => MixedOutcome(
          round: round,
          answers: answers,
          plays: List.filled(6, 1),
        ),
        throwsArgumentError,
      );
    });
  });
}
