import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';
import 'balanced_draw.dart';
import 'scale_degree.dart' show timedSecondsPerItem;
import 'step_size.dart' show StepRegister, StepRegisterInfo;

/// Seviye 9+ scale recognition as a measured package round (the quiz
/// engine's scale trainer writes no package result). Each item plays one
/// scale up from a root that changes per item; the learner names it.
enum ScaleKind {
  major,
  naturalMinor,
  harmonicMinor,
  pentatonicMajor,
  pentatonicMinor,
  dorian,
  mixolydian,
  lydian,
  phrygian,
}

extension ScaleKindInfo on ScaleKind {
  /// Semitones above the root, one octave, root included, octave not.
  List<int> get steps => switch (this) {
    ScaleKind.major => const [0, 2, 4, 5, 7, 9, 11],
    ScaleKind.naturalMinor => const [0, 2, 3, 5, 7, 8, 10],
    ScaleKind.harmonicMinor => const [0, 2, 3, 5, 7, 8, 11],
    ScaleKind.pentatonicMajor => const [0, 2, 4, 7, 9],
    ScaleKind.pentatonicMinor => const [0, 3, 5, 7, 10],
    ScaleKind.dorian => const [0, 2, 3, 5, 7, 9, 10],
    ScaleKind.mixolydian => const [0, 2, 4, 5, 7, 9, 10],
    ScaleKind.lydian => const [0, 2, 4, 6, 7, 9, 11],
    ScaleKind.phrygian => const [0, 1, 3, 5, 7, 8, 10],
  };

  /// The id the quiz engine's scale trainer uses for the same scale.
  String get id => switch (this) {
    ScaleKind.major => 'major',
    ScaleKind.naturalMinor => 'natural_minor',
    ScaleKind.harmonicMinor => 'harmonic_minor',
    ScaleKind.pentatonicMajor => 'pentatonic_major',
    ScaleKind.pentatonicMinor => 'pentatonic_minor',
    ScaleKind.dorian => 'dorian',
    ScaleKind.mixolydian => 'mixolydian',
    ScaleKind.lydian => 'lydian',
    ScaleKind.phrygian => 'phrygian',
  };
}

class ScaleChoiceLevel {
  const ScaleChoiceLevel({
    required this.exerciseId,
    required this.scales,
    required this.items,
    this.newScales,
    this.register = StepRegister.middle,
    this.secondsPerItem,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;
  final List<ScaleKind> scales;

  /// 8 with two answers (7 of 8), 6 with three or more (5 of 6): decision
  /// K1, the shared one-mistake criterion.
  final int items;
  final List<ScaleKind>? newScales;
  List<ScaleKind> get exampleScales => newScales ?? scales;
  final StepRegister register;

  /// Seconds to answer once the item was heard (Seviye 16–17); null = no
  /// limit. A timed level is its own exercise id, so its own cohort.
  final int? secondsPerItem;
  final String contentVersion;
  final ContentReviewStatus review;
}

const _nine = [
  ScaleKind.major,
  ScaleKind.naturalMinor,
  ScaleKind.harmonicMinor,
  ScaleKind.pentatonicMajor,
  ScaleKind.pentatonicMinor,
  ScaleKind.dorian,
  ScaleKind.mixolydian,
  ScaleKind.lydian,
  ScaleKind.phrygian,
];

/// Seviye 9: major or natural minor; two answers, 8 items.
const draftScaleMajorMinorLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-major-minor',
  scales: [ScaleKind.major, ScaleKind.naturalMinor],
  items: 8,
);

/// Seviye 10: + harmonic minor.
const draftScaleHarmonicLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-harmonic',
  scales: [ScaleKind.major, ScaleKind.naturalMinor, ScaleKind.harmonicMinor],
  items: 6,
  newScales: [ScaleKind.harmonicMinor],
);

/// Seviye 11: + the two pentatonics (five).
const draftScalePentatonicLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-pentatonic',
  scales: [
    ScaleKind.major,
    ScaleKind.naturalMinor,
    ScaleKind.harmonicMinor,
    ScaleKind.pentatonicMajor,
    ScaleKind.pentatonicMinor,
  ],
  items: 6,
  newScales: [ScaleKind.pentatonicMajor, ScaleKind.pentatonicMinor],
);

/// Seviye 12: + Dorian and Mixolydian (seven).
const draftScaleModesLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-modes',
  scales: [
    ScaleKind.major,
    ScaleKind.naturalMinor,
    ScaleKind.harmonicMinor,
    ScaleKind.pentatonicMajor,
    ScaleKind.pentatonicMinor,
    ScaleKind.dorian,
    ScaleKind.mixolydian,
  ],
  items: 6,
  newScales: [ScaleKind.dorian, ScaleKind.mixolydian],
);

/// Seviye 13: + Lydian and Phrygian (nine).
const draftScaleNineLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-nine',
  scales: _nine,
  items: 6,
  newScales: [ScaleKind.lydian, ScaleKind.phrygian],
);

/// Seviye 14: the nine, low or high.
const draftScaleRegisterLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-register',
  scales: _nine,
  items: 6,
  newScales: [],
  register: StepRegister.lowAndHigh,
);

/// Seviye 16: the nine scales, 15 s each once heard.
const draftScaleTimedLevel = ScaleChoiceLevel(
  exerciseId: 'draft-scale-timed',
  scales: _nine,
  items: 6,
  newScales: [],
  secondsPerItem: timedSecondsPerItem,
);

const scaleChoiceLevels = [
  draftScaleMajorMinorLevel,
  draftScaleHarmonicLevel,
  draftScalePentatonicLevel,
  draftScaleModesLevel,
  draftScaleNineLevel,
  draftScaleRegisterLevel,
  draftScaleTimedLevel,
];

class ScaleChoiceItem {
  ScaleChoiceItem({required this.rootHz, required this.scale}) {
    if (!rootHz.isFinite || rootHz < 80 || rootHz * 2 > 1200) {
      throw ArgumentError('Scale outside 80–1200 Hz');
    }
  }
  final double rootHz;
  final ScaleKind scale;

  /// The scale going up, root to octave.
  List<double> get hz => [
    for (final s in [...scale.steps, 12])
      rootHz * math.pow(2, s / 12).toDouble(),
  ];
}

class ScaleChoiceRound {
  ScaleChoiceRound._(this.level, this.items);

  factory ScaleChoiceRound.generate(ScaleChoiceLevel level, math.Random rng) {
    final scales = drawBalanced(
      level.scales,
      level.items,
      rng,
      fresh: level.newScales,
    );
    final roots = level.register.bases;
    return ScaleChoiceRound._(level, [
      for (final s in scales)
        ScaleChoiceItem(rootHz: roots[rng.nextInt(roots.length)], scale: s),
    ]);
  }

  final ScaleChoiceLevel level;
  final List<ScaleChoiceItem> items;
}

class ScaleChoiceOutcome {
  ScaleChoiceOutcome({
    required this.round,
    required List<ScaleKind?> answers,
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

  static const version = 'scale-choice-1';

  final ScaleChoiceRound round;
  final List<ScaleKind?> answers;
  final List<int> plays;

  /// Items whose answer time ran out: counted wrong, never unmeasured.
  final List<bool> timedOut;

  bool get measured => [
    for (var i = 0; i < answers.length; i++) answers[i] != null || timedOut[i],
  ].every((x) => x);
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.items[i].scale) i,
  ].length;

  ExerciseResult toResult({
    required String sessionId,
    required DateTime createdAt,
  }) {
    final total = round.items.length;
    return ExerciseResult(
      sessionId: sessionId,
      exerciseId: round.level.exerciseId,
      skill: Skill.melody,
      target: {
        'scales': [for (final s in round.level.scales) s.id],
        'direction': 'up',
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
