import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';
import 'balanced_draw.dart';
import 'step_size.dart' show StepRegister, StepRegisterInfo;

/// Seviye 6+ scale degree hearing (design doc 2026-12-04 §2, decision K3).
/// Each item sets up a key with a melodic context (no chord, no recording):
/// 1-3-5-8-5-3-1 up and down, ending on 1, 3 or 5 so the last context note
/// never always is Do. After about one second of silence the target note
/// sounds on its own; the learner names its degree. The key changes every
/// item. Perception only: nothing about singing is inferred.
///
/// Degrees are semitones above the tonic (0 = 1 · Do … 11 = 7 · Ti), so the
/// twelve chromatic answers share one label table with the note trainer.
/// The old INT-01a round (interval_identification.dart) stays untouched.
class ScaleDegreeLevel {
  const ScaleDegreeLevel({
    required this.exerciseId,
    required this.degrees,
    this.items = 6,
    this.newDegrees,
    this.register = StepRegister.middle,
    this.secondsPerItem,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;

  /// The answers, semitones above the tonic (0–11), lowest first.
  final List<int> degrees;

  /// Questions per round; the shared one-mistake criterion applies.
  final int items;

  /// Degrees this level introduces: asked first in a short round and the
  /// only unscored examples. Null = every degree.
  final List<int>? newDegrees;
  List<int> get exampleDegrees => newDegrees ?? degrees;

  /// Where the tonic lies.
  final StepRegister register;

  /// Seconds to answer once the item was heard (Seviye 16–17); null = no
  /// limit. A timed level is its own exercise id, so its own cohort.
  final int? secondsPerItem;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// Seviye 6: 1, 3 and 5.
const draftDegree135Level = ScaleDegreeLevel(
  exerciseId: 'draft-degree-135',
  degrees: [0, 4, 7],
);

/// Seviye 7: + 2, 4, 6 (six answers).
const draftDegreeSixLevel = ScaleDegreeLevel(
  exerciseId: 'draft-degree-six',
  degrees: [0, 2, 4, 5, 7, 9],
  newDegrees: [2, 5, 9],
);

/// Seviye 8: + 7, the leading tone (seven answers).
const draftDegreeSevenLevel = ScaleDegreeLevel(
  exerciseId: 'draft-degree-seven',
  degrees: [0, 2, 4, 5, 7, 9, 11],
  newDegrees: [11],
);

/// Seviye 13: + ♭3, ♯4, ♭7 (ten answers).
const draftDegreeAlteredLevel = ScaleDegreeLevel(
  exerciseId: 'draft-degree-altered',
  degrees: [0, 2, 3, 4, 5, 6, 7, 9, 10, 11],
  newDegrees: [3, 6, 10],
);

/// Seviye 14: the ten degrees with the key low or high.
const draftDegreeRegisterLevel = ScaleDegreeLevel(
  exerciseId: 'draft-degree-register',
  degrees: [0, 2, 3, 4, 5, 6, 7, 9, 10, 11],
  newDegrees: [],
  register: StepRegister.lowAndHigh,
);

/// Seconds per item in the timed rounds (design doc §5.2, S16–S17).
const timedSecondsPerItem = 15;

/// Seviye 16: the ten degrees, 15 s each once heard.
const draftDegreeTimedLevel = ScaleDegreeLevel(
  exerciseId: 'draft-degree-timed',
  degrees: [0, 2, 3, 4, 5, 6, 7, 9, 10, 11],
  newDegrees: [],
  secondsPerItem: timedSecondsPerItem,
);

const scaleDegreeLevels = [
  draftDegree135Level,
  draftDegreeSixLevel,
  draftDegreeSevenLevel,
  draftDegreeAlteredLevel,
  draftDegreeRegisterLevel,
  draftDegreeTimedLevel,
];

/// The melodic context, as degrees above the tonic: up the tonic triad to
/// the octave and back down, stopping on [end] (0, 4 or 7).
List<int> degreeContext(int end) => switch (end) {
  0 => const [0, 4, 7, 12, 7, 4, 0],
  4 => const [0, 4, 7, 12, 7, 4],
  7 => const [0, 4, 7, 12, 7],
  _ => throw ArgumentError('Context ends on 0, 4 or 7'),
};

/// Context endings, used in turn (balanced over a round).
const degreeContextEnds = [0, 4, 7];

/// Seconds of silence between the context and the target (K3: about 1 s).
const degreeContextGap = 1.0;

class ScaleDegreeItem {
  ScaleDegreeItem({
    required this.tonicHz,
    required this.degree,
    required this.contextEnd,
  }) {
    if (degree < 0 || degree > 11) throw ArgumentError('Degree 0–11');
    if (!degreeContextEnds.contains(contextEnd)) {
      throw ArgumentError('Context ends on 0, 4 or 7');
    }
    if (!tonicHz.isFinite || tonicHz < 80 || hzOf(12) > 1200) {
      throw ArgumentError('Context outside 80–1200 Hz');
    }
  }
  final double tonicHz;
  final int degree;
  final int contextEnd;
  double hzOf(int semitones) =>
      tonicHz * math.pow(2, semitones / 12).toDouble();
  double get targetHz => hzOf(degree);
  List<double> get contextHz => [
    for (final d in degreeContext(contextEnd)) hzOf(d),
  ];
}

class ScaleDegreeRound {
  ScaleDegreeRound._(this.level, this.items);

  /// Degrees balanced over the round; key and context ending drawn per
  /// item, the endings in turn so each comes up about equally often.
  factory ScaleDegreeRound.generate(ScaleDegreeLevel level, math.Random rng) {
    final degrees = drawBalanced(
      level.degrees,
      level.items,
      rng,
      fresh: level.newDegrees,
    );
    final ends = drawBalanced(degreeContextEnds, level.items, rng);
    final tonics = level.register.bases;
    return ScaleDegreeRound._(level, [
      for (final (i, d) in degrees.indexed)
        ScaleDegreeItem(
          tonicHz: tonics[rng.nextInt(tonics.length)],
          degree: d,
          contextEnd: ends[i],
        ),
    ]);
  }

  final ScaleDegreeLevel level;
  final List<ScaleDegreeItem> items;
}

class ScaleDegreeOutcome {
  ScaleDegreeOutcome({
    required this.round,
    required List<int?> answers,
    required List<int> plays,
    List<bool>? timedOut,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays),
       timedOut = List.unmodifiable(
         timedOut ?? List.filled(answers.length, false),
       ) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        this.timedOut.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
    for (var i = 0; i < answers.length; i++) {
      if (this.timedOut[i] &&
          (answers[i] != null || round.level.secondsPerItem == null)) {
        throw ArgumentError('Only an unanswered timed item can time out');
      }
    }
  }

  static const version = 'scale-degree-1';

  final ScaleDegreeRound round;
  final List<int?> answers;
  final List<int> plays;

  /// Items whose answer time ran out: counted wrong, never unmeasured.
  final List<bool> timedOut;

  bool get measured => [
    for (var i = 0; i < answers.length; i++) answers[i] != null || timedOut[i],
  ].every((x) => x);
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.items[i].degree) i,
  ].length;

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.items.length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: round.level.exerciseId,
      skill: Skill.interval,
      target: {
        'degrees': round.level.degrees,
        'context': 'melodic',
        'contextEnds': [for (final i in round.items) i.contextEnd],
        'tonicsHz': [for (final i in round.items) i.tonicHz],
        if (round.level.register != StepRegister.middle)
          'register': round.level.register.name,
        if (round.level.secondsPerItem != null)
          'secondsPerItem': round.level.secondsPerItem,
        'items': total,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? correctCount : null,
        'total': total,
        'referencePlays': plays.fold<int>(0, math.max),
        if (round.level.secondsPerItem != null)
          'timedOut': timedOut.where((t) => t).length,
      },
      scores: measured
          ? ExerciseScores(
              overall: ScoreMetric.measured(100 * correctCount / total),
              accuracy: ScoreMetric.measured(100 * correctCount / total),
              timing: const ScoreMetric.notApplicable(),
              stability: const ScoreMetric.notApplicable(),
              memory: const ScoreMetric.notApplicable(),
            )
          : const ExerciseScores(),
      measurementStatus: measured
          ? MeasurementStatus.valid
          : MeasurementStatus.invalid,
      contentVersion: round.level.contentVersion,
      createdAt: createdAt,
      provenance: const MeasurementProvenance(
        source: MeasurementSource.touch,
        analyzerVersion: version,
      ),
    );
  }
}
