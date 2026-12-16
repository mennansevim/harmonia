import 'dart:math';

import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';

enum SimpleMeter {
  duple(2),
  triple(3);

  const SimpleMeter(this.beats);
  final int beats;

  Set<int> get downbeats => {for (var i = 0; i < 12; i += beats) i};
}

/// Draft duple/triple listening: same number of clicks and matched tempi;
/// the recurring accent, not the clip length or tempo, identifies metre.
class MeterChoice {
  MeterChoice(Random random)
    : items = List.unmodifiable(
        [
          for (final spacing in [520, 600, 660, 720])
            for (final meter in SimpleMeter.values) (meter, spacing),
        ]..shuffle(random),
      );

  static const exerciseId = 'draft-meter-choice-2-4-3-4';
  static const contentVersion = 'draft-1';
  static const analyzerVersion = 'meter-choice-1';
  final List<(SimpleMeter, int)> items;

  ExerciseResult result(
    List<int?> answers,
    List<int> plays, {
    required String sessionId,
    required DateTime createdAt,
  }) {
    if (answers.length != items.length ||
        plays.length != items.length ||
        answers.any(
          (a) => a != null && (a < 0 || a >= SimpleMeter.values.length),
        ) ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Invalid meter choice answers or plays');
    }
    final measured =
        !answers.contains(null) && plays.every((count) => count > 0);
    final hits = [
      for (final (index, item) in items.indexed)
        if (answers[index] == item.$1.index) index,
    ].length;
    final accuracy = measured
        ? ScoreMetric.measured(100 * hits / items.length)
        : const ScoreMetric.notMeasured();
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: exerciseId,
      skill: Skill.rhythm,
      target: const {
        'meters': ['2/4', '3/4'],
        'items': 8,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? hits : null,
        'total': items.length,
        'referencePlays': plays.reduce(max),
      },
      scores: ExerciseScores(
        overall: accuracy,
        accuracy: accuracy,
        timing: const ScoreMetric.notApplicable(),
        stability: const ScoreMetric.notApplicable(),
        memory: const ScoreMetric.notApplicable(),
      ),
      contentVersion: contentVersion,
      provenance: const MeasurementProvenance(
        source: MeasurementSource.touch,
        analyzerVersion: analyzerVersion,
      ),
      createdAt: createdAt,
    );
  }
}
