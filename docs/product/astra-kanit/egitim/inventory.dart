// Archived evidence script (ASTRA-01); prints its report by design.
// ignore_for_file: avoid_print

import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/domain/perception/melodic_contour.dart';

/// Example clips the practice page offers before item 1 (package_flow.dart
/// packageExercise), and the scored items of one round.
(int examples, int items) shape(PackageTask t) => switch (t.kind) {
  PackageTaskKind.pitchPair => (2, 8),
  PackageTaskKind.contour => (contourLevel(t.exerciseId).shapes.length, 8),
  PackageTaskKind.stepSize => (t.stepSizeLevel.exampleSteps.length, t.stepSizeLevel.items),
  PackageTaskKind.scaleDegree => (t.scaleDegreeLevel.exampleDegrees.length, t.scaleDegreeLevel.items),
  PackageTaskKind.scaleChoice => (t.scaleChoiceLevel.exampleScales.length, t.scaleChoiceLevel.items),
  PackageTaskKind.meterChoice => (2, 8),
  PackageTaskKind.mixed => (0, t.mixedLevel.items),
  PackageTaskKind.melodicDictation => (0, t.melodicDictationLevel.items),
  PackageTaskKind.rhythmDictation => (0, t.rhythmDictationLevel.items),
  PackageTaskKind.rhythm => (0, 1),
  PackageTaskKind.sing => (0, 0),
};

void main() {
  var stepsWithEx = 0, stepsNoEx = 0, clips = 0, scoredItems = 0, scoredRounds = 0;
  for (final l in programmeLevels) {
    final rows = <String>[];
    for (final s in l.steps) {
      if (s.isCheck) {
        final parts = [for (final p in s.parts) shape(p.task)];
        scoredRounds += parts.length;
        scoredItems += parts.fold(0, (n, p) => n + p.$2);
        rows.add('CHECK(${[for (final p in s.parts) '${p.task.kind.name}:${p.task.exerciseId}'].join('+')})');
        continue;
      }
      final t = s.task!;
      if (t.kind == PackageTaskKind.sing) {
        rows.add('sing:${t.exerciseId}');
        continue;
      }
      final (ex, items) = shape(t);
      scoredRounds++;
      scoredItems += items;
      if (ex > 0) {
        stepsWithEx++;
        clips += ex;
      } else {
        stepsNoEx++;
      }
      final extra = switch (t.kind) {
        PackageTaskKind.stepSize =>
          ' steps=${t.stepSizeLevel.steps.length} dir=${t.stepSizeLevel.direction.name} reg=${t.stepSizeLevel.register.name} tonicCtx=${t.stepSizeLevel.tonicContext}',
        PackageTaskKind.scaleDegree =>
          ' degrees=${t.scaleDegreeLevel.degrees} reg=${t.scaleDegreeLevel.register.name} sec=${t.scaleDegreeLevel.secondsPerItem}',
        PackageTaskKind.scaleChoice =>
          ' scales=${t.scaleChoiceLevel.scales.length} reg=${t.scaleChoiceLevel.register.name} sec=${t.scaleChoiceLevel.secondsPerItem}',
        PackageTaskKind.melodicDictation =>
          ' notes=${t.melodicDictationLevel.notes} keys=${t.melodicDictationLevel.keys.map((k) => k.id).toList()} maxListens=${t.melodicDictationLevel.maxListens} degreeAns=${t.melodicDictationLevel.degreeAnswer}',
        PackageTaskKind.rhythmDictation =>
          ' mode=${t.rhythmDictationLevel.mode.name} boxes=${t.rhythmDictationLevel.boxes.length}',
        PackageTaskKind.rhythm =>
          ' taps=${t.rhythmPattern.exercise.protocol.rhythmOnsetsBeats.length} bpm=${t.rhythmPattern.exercise.protocol.tempoBpm} meter=${t.rhythmPattern.exercise.protocol.meterNumerator}/${t.rhythmPattern.exercise.protocol.meterDenominator} dots=${t.rhythmPattern.showsBeats} plays=${t.rhythmPattern.exercise.protocol.maxReferencePlays}',
        PackageTaskKind.contour => ' notes=${contourLevel(t.exerciseId).noteCount} shapes=${contourLevel(t.exerciseId).shapes.length}',
        _ => '',
      };
      rows.add('${s.optional ? "(opt)" : ""}${t.kind.name}:${t.exerciseId} ex=$ex items=$items$extra');
    }
    print('L${l.number} ${l.title}');
    for (final r in rows) {
      print('   $r');
    }
  }
  print('practice steps with examples=$stepsWithEx, without=$stepsNoEx, example clips=$clips');
  print('scored rounds (practice+check parts)=$scoredRounds, scored items=$scoredItems');
}
