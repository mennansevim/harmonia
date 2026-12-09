import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/trainer/domain/learning_package.dart';

/// The rhythm concept ladder of the 2026-12-09 revision: one concept per
/// level inside the programme; free practice keeps the length ladder.
void main() {
  Set<String> rhythmIdsOf(PackageLevel l) => {
    for (final s in l.practice)
      if (s.task!.kind == PackageTaskKind.rhythm) s.task!.exerciseId,
    for (final p in l.check.parts)
      if (p.task.kind == PackageTaskKind.rhythm) p.task.exerciseId,
  };

  test('each level from 2 to 13 trains its own concept', () {
    const expected = {
      2: {'concept-rest-a', 'concept-rest-b', 'concept-rest-c'},
      3: {'concept-long'},
      4: {'draft-rhythm-syncopation', 'concept-offbeat'},
      5: {'concept-dotted'},
      6: {'concept-three-four'},
      7: {'concept-sixteenths'},
      8: {'concept-six-eight'},
      9: {'concept-syncopation'},
      10: {'concept-aksak-5-8'},
      11: {'concept-aksak-7-8'},
      12: {'concept-aksak-9-8'},
      13: {'concept-triplets'},
    };
    for (final l in programmeLevels) {
      final want = expected[l.number];
      if (want == null) continue;
      expect(rhythmIdsOf(l), want, reason: 'Seviye ${l.number}');
    }
  });

  test('levels 2–13 no longer use the length ladder', () {
    for (final l in programmeLevels.where(
      (l) => l.number >= 2 && l.number <= 13,
    )) {
      for (final id in rhythmIdsOf(l)) {
        expect(id, isNot(startsWith('ladder-rhythm-')), reason: id);
      }
    }
  });

  test('the added steps on 8, 10 and 12 are optional', () {
    for (final l in programmeLevels.where(
      (l) => const {8, 10, 12}.contains(l.number),
    )) {
      final step = l.practice.singleWhere((s) => s.id == '${l.id}.rhythm');
      expect(step.optional, isTrue);
      expect(l.required, isNot(contains(step)));
    }
  });

  test('concept patterns are valid, unique and keep 7–13 taps', () {
    final ids = <String>{};
    for (final p in rhythmConceptPatterns) {
      final id = p.exercise.exercise.id;
      expect(ids.add(id), isTrue, reason: id);
      expect(id, startsWith('concept-'));
      expect(p.review, ContentReviewStatus.draftAwaitingEducator);
      final onsets = p.exercise.protocol.rhythmOnsetsBeats;
      expect(onsets.first, 0);
      expect(onsets.length, inInclusiveRange(7, 13), reason: id);
    }
    // No 10/8 before an educator approves it.
    expect(ids.where((id) => id.contains('10-8')), isEmpty);
  });

  test('the metre travels with the pattern', () {
    int meterOf(String id) => rhythmConceptPatterns
        .singleWhere((p) => p.exercise.exercise.id == id)
        .exercise
        .protocol
        .meterNumerator;
    expect(meterOf('concept-three-four'), 3);
    expect(meterOf('concept-six-eight'), 6);
    expect(meterOf('concept-aksak-5-8'), 5);
    expect(meterOf('concept-aksak-7-8'), 7);
    expect(meterOf('concept-aksak-9-8'), 9);
  });

  test('free practice keeps the length ladder', () {
    final ids = [for (final p in rhythmLadderPatterns) p.exercise.exercise.id];
    expect(ids, contains('ladder-rhythm-16'));
    expect(ids, contains('ladder-rhythm-master-16'));
    expect(ids.where((id) => id.startsWith('concept-')), isEmpty);
  });
}
