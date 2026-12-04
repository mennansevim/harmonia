import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';

/// PKG-02 "whole tone or semitone?" — two tones one after the other, the
/// second higher; the learner names the step. A perception task answered by
/// tapping: the answer itself is the measurement, nothing about singing.
///
/// The round's start note changes per item, so naming the step never rests
/// on a remembered pitch; only the unscored examples start on the same note
/// (Do–Re♭, Do–Re) to show the difference once.
///
/// PKG-02 levels 4–5 reuse it for wider ascending intervals (thirds, the
/// fourth and the fifth): the same task, more answers, a longer round.
enum StepSize {
  semitone,
  wholeTone,
  minorThird,
  majorThird,
  perfectFourth,
  perfectFifth,
}

extension StepSizeInfo on StepSize {
  int get semitones => switch (this) {
    StepSize.semitone => 1,
    StepSize.wholeTone => 2,
    StepSize.minorThird => 3,
    StepSize.majorThird => 4,
    StepSize.perfectFourth => 5,
    StepSize.perfectFifth => 7,
  };
}

class StepSizeLevel {
  const StepSizeLevel({
    required this.exerciseId,
    required this.steps,
    this.items = 4,
    this.newSteps,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;

  /// The answers offered, smallest first; a round uses each of them as
  /// evenly as its length allows.
  final List<StepSize> steps;

  /// Questions per round. The shared criterion allows one mistake, so 6
  /// items means 5 of 6 (user decision 2026-12-04 for the new interval
  /// levels); the original whole/half-step level keeps 4.
  final int items;

  /// The steps this level introduces: the only unscored examples.
  final List<StepSize>? newSteps;

  List<StepSize> get exampleSteps => newSteps ?? steps;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// Draft level (developer proposal; educator review pending).
const draftStepSizeLevel = StepSizeLevel(
  exerciseId: 'draft-step-size-12',
  steps: [StepSize.semitone, StepSize.wholeTone],
);

/// Level 4 draft: the two seconds plus the two thirds; 5 of 6 to pass.
const draftIntervalThirdsLevel = StepSizeLevel(
  exerciseId: 'draft-interval-thirds',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
  ],
  items: 6,
  newSteps: [StepSize.minorThird, StepSize.majorThird],
);

/// Level 5 draft, first step: the fifth joins the four; 5 of 6.
const draftIntervalFifthLevel = StepSizeLevel(
  exerciseId: 'draft-interval-fifth',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
    StepSize.perfectFifth,
  ],
  items: 6,
  newSteps: [StepSize.perfectFifth],
);

/// Level 5 draft, second step: the fourth joins as well; 5 of 6.
const draftIntervalFourthLevel = StepSizeLevel(
  exerciseId: 'draft-interval-fourth',
  steps: [
    StepSize.semitone,
    StepSize.wholeTone,
    StepSize.minorThird,
    StepSize.majorThird,
    StepSize.perfectFourth,
    StepSize.perfectFifth,
  ],
  items: 6,
  newSteps: [StepSize.perfectFourth, StepSize.perfectFifth],
);

/// Every interval-choice level a package can name.
const stepSizeLevels = [
  draftStepSizeLevel,
  draftIntervalThirdsLevel,
  draftIntervalFifthLevel,
  draftIntervalFourthLevel,
];

/// Middle C, where both unscored examples start.
const stepSizeExampleRoot = 261.63;

/// The example pair of [step] from [stepSizeExampleRoot]: Do–Re♭ or Do–Re.
List<double> stepSizeExample(StepSize step) => [
  stepSizeExampleRoot,
  stepSizeExampleRoot * math.pow(2, step.semitones / 12).toDouble(),
];

class StepSizeItem {
  StepSizeItem({required this.firstHz, required this.step}) {
    if (!firstHz.isFinite || firstHz < 80 || secondHz > 1200) {
      throw ArgumentError('Tone outside 80–1200 Hz');
    }
  }
  final double firstHz;
  final StepSize step;
  double get secondHz => firstHz * math.pow(2, step.semitones / 12).toDouble();
}

class StepSizeRound {
  StepSizeRound._(this.level, this.items);

  /// Comfortable A3–A4 start notes, so the pair never always starts on Do.
  static const bases = [220.0, 246.94, 261.63, 293.66, 329.63, 349.23, 392.0];

  /// Each offered step the same number of times, in seeded random order,
  /// so always answering one step scores at chance.
  factory StepSizeRound.generate(
    StepSizeLevel level,
    math.Random rng, {
    int count = 4,
  }) {
    final steps = [
      for (var i = 0; i < count; i++) level.steps[i % level.steps.length],
    ]..shuffle(rng);
    return StepSizeRound._(level, [
      for (final step in steps)
        StepSizeItem(firstHz: bases[rng.nextInt(bases.length)], step: step),
    ]);
  }

  final StepSizeLevel level;
  final List<StepSizeItem> items;
}

class StepSizeOutcome {
  StepSizeOutcome({
    required this.round,
    required List<StepSize?> answers,
    required List<int> plays,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
  }

  static const version = 'step-size-1';

  final StepSizeRound round;
  final List<StepSize?> answers;
  final List<int> plays;

  bool get measured => !answers.contains(null);
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.items[i].step) i,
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
        'steps': [for (final s in round.level.steps) s.semitones],
        'direction': 'up',
        'items': total,
      },
      measurements: {
        'dimension': 'perception',
        'correct': measured ? correctCount : null,
        'total': total,
        'referencePlays': plays.fold<int>(0, math.max),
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
