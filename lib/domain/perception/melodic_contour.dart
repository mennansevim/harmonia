import 'dart:math' as math;

import '../content/rhythm_patterns.dart' show ContentReviewStatus;
import '../models/exercise.dart';
import '../models/exercise_result.dart';
import '../models/measurement_provenance.dart';
import '../models/score_metric.dart';

/// PKG-01 "which way does the motif go?" — a perception task answered by
/// tapping. No microphone: the answer itself is the measurement. It says
/// nothing about singing the motif (production is a different skill).
enum ContourShape { up, down, arch, valley }

class ContourLevel {
  const ContourLevel({
    required this.exerciseId,
    required this.noteCount,
    required this.shapes,
    this.contentVersion = 'draft-1',
    this.review = ContentReviewStatus.draftAwaitingEducator,
  });
  final String exerciseId;
  final int noteCount;

  /// The answers offered; every round uses each of them equally often.
  final List<ContourShape> shapes;
  final String contentVersion;
  final ContentReviewStatus review;
}

/// Draft levels (developer proposal; educator review pending).
const List<ContourLevel> draftContourLevels = [
  ContourLevel(
    exerciseId: 'draft-contour-3',
    noteCount: 3,
    shapes: [ContourShape.up, ContourShape.down],
  ),
  ContourLevel(
    exerciseId: 'draft-contour-4',
    noteCount: 4,
    shapes: [
      ContourShape.up,
      ContourShape.down,
      ContourShape.arch,
      ContourShape.valley,
    ],
  ),
];

ContourLevel contourLevel(String exerciseId) =>
    draftContourLevels.firstWhere((l) => l.exerciseId == exerciseId);

/// Semitone steps above the base per rising motif; falling motifs are the
/// same notes backwards, valleys are arches mirrored. Every step between
/// neighbours is at least a whole tone, so the direction never hinges on a
/// semitone.
const _rising3 = [
  [0, 2, 4],
  [0, 3, 7],
  [0, 4, 7],
  [0, 2, 5],
];
const _rising4 = [
  [0, 2, 4, 7],
  [0, 2, 5, 7],
  [0, 3, 5, 7],
];
const _arch4 = [
  [0, 4, 7, 4],
  [0, 5, 2, 0],
  [0, 2, 7, 4],
];

List<List<int>> _templates(ContourShape shape, int notes) {
  final rising = notes == 3 ? _rising3 : _rising4;
  return switch (shape) {
    ContourShape.up => rising,
    ContourShape.down => [for (final t in rising) t.reversed.toList()],
    ContourShape.arch => _arch4,
    ContourShape.valley => [
      for (final t in _arch4) [for (final s in t) 7 - s],
    ],
  };
}

class ContourItem {
  ContourItem({required this.hz, required this.shape}) {
    if (hz.length < 2) throw ArgumentError('A motif needs 2+ notes');
    for (final f in hz) {
      if (!f.isFinite || f < 80 || f > 1200) {
        throw ArgumentError('Tone outside 80–1200 Hz');
      }
    }
  }
  final List<double> hz;
  final ContourShape shape;
}

/// One unscored example motif of [shape] for the "listen first" panel:
/// the first template from middle C. Never part of a round's result.
List<double> contourExample(ContourLevel level, ContourShape shape) => [
  for (final s in _templates(shape, level.noteCount).first)
    261.63 * math.pow(2, s / 12).toDouble(),
];

/// How [item] would sound with [shape] instead, from the same first note:
/// what a learner who picked [shape] can compare it with. The mirror shape
/// is the tune turned upside down; any other uses the level's first motif.
List<double> contourAs(
  ContourLevel level,
  ContourItem item,
  ContourShape shape,
) {
  if (shape == item.shape) return item.hz;
  final first = item.hz.first;
  final mirror = switch (item.shape) {
    ContourShape.up => ContourShape.down,
    ContourShape.down => ContourShape.up,
    ContourShape.arch => ContourShape.valley,
    ContourShape.valley => ContourShape.arch,
  };
  if (shape == mirror) return [for (final f in item.hz) first * first / f];
  final steps = _templates(shape, level.noteCount).first;
  return [
    for (final s in steps)
      first * math.pow(2, (s - steps.first) / 12).toDouble(),
  ];
}

class ContourRound {
  ContourRound._(this.level, this.items);

  static const itemCount = 8;

  /// Each offered shape the same number of times, in seeded random order,
  /// so always answering one shape scores at chance.
  factory ContourRound.generate(
    ContourLevel level,
    math.Random rng, {
    int count = itemCount,
  }) {
    const bases = [220.0, 246.94, 261.63, 293.66, 329.63];
    final shapes = [
      for (var i = 0; i < count; i++) level.shapes[i % level.shapes.length],
    ]..shuffle(rng);
    return ContourRound._(level, [
      for (final shape in shapes)
        () {
          final options = _templates(shape, level.noteCount);
          final steps = options[rng.nextInt(options.length)];
          final base = bases[rng.nextInt(bases.length)];
          return ContourItem(
            hz: [for (final s in steps) base * math.pow(2, s / 12).toDouble()],
            shape: shape,
          );
        }(),
    ]);
  }

  final ContourLevel level;
  final List<ContourItem> items;
}

class ContourOutcome {
  ContourOutcome({
    required this.round,
    required List<ContourShape?> answers,
    required List<int> plays,
  }) : answers = List.unmodifiable(answers),
       plays = List.unmodifiable(plays) {
    if (answers.length != round.items.length ||
        plays.length != round.items.length ||
        plays.any((p) => p < 0)) {
      throw ArgumentError('Answers/plays must match items');
    }
  }

  static const version = 'melodic-contour-1';

  final ContourRound round;
  final List<ContourShape?> answers;
  final List<int> plays;

  bool get measured => !answers.contains(null);
  int get correctCount => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i] == round.items[i].shape) i,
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
        'notes': round.level.noteCount,
        'shapes': [for (final s in round.level.shapes) s.name],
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
