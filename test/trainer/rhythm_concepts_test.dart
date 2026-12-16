import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/content/rhythm_concepts.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';
import 'package:resonia/domain/audio/rhythm_reference_clock.dart';
import 'package:resonia/infrastructure/audio/click_track.dart';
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
      expect(
        onsets.length,
        inInclusiveRange(7, masterConceptIds.contains(id) ? 16 : 13),
        reason: id,
      );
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

  test('master concepts use stable steps and one listen without dots', () {
    const expected = [
      (15, masterConcept12, 12, 'l1.s3'),
      (16, masterConcept14, 14, 'l2.s4'),
      (17, masterConcept16, 16, 'l3.s3'),
    ];
    for (final (number, id, beats, stepSuffix) in expected) {
      final level = programmeLevels[number - 1];
      final step = level.required.singleWhere(
        (s) => s.id == 'mixed-rehearsal.$stepSuffix',
      );
      expect(step.task!.exerciseId, id);
      final p = step.task!.rhythmPattern;
      expect(p.showsBeats, isFalse);
      final protocol = p.exercise.protocol;
      expect(protocol.maxReferencePlays, 1);
      expect(protocol.rhythmOnsetsBeats, hasLength(beats));
      expect(RhythmReferenceClock.onsetsMs(protocol), hasLength(beats));
      final kinds = <double>{
        for (var i = 1; i < beats; i++)
          ((protocol.rhythmOnsetsBeats[i] - protocol.rhythmOnsetsBeats[i - 1]) *
                  12)
              .roundToDouble(),
      };
      expect(kinds.length, greaterThanOrEqualTo(4));
      for (final part in level.check.parts.where(
        (p) => p.reviewStepId == step.id,
      )) {
        expect(part.task.exerciseId, id);
      }
    }
  });

  test('level 14 changes meter without adding a requirement or a tap', () {
    final level = programmeLevels.singleWhere((level) => level.number == 14);
    final step = level.practice.singleWhere(
      (s) => s.task?.exerciseId == changingMeterConceptId,
    );
    expect(step.optional, isTrue);
    expect(level.required, isNot(contains(step)));
    expect(
      level.check.parts.map((part) => part.task.exerciseId),
      isNot(contains(changingMeterConceptId)),
    );
    final pattern = rhythmConceptPatterns.singleWhere(
      (p) => p.exercise.exercise.id == changingMeterConceptId,
    );
    expect(pattern.showsBeats, isFalse);
    final onsets = RhythmReferenceClock.onsetsMs(pattern.exercise.protocol)!;
    expect(onsets, List.generate(10, (i) => i * 750));
    expect(changingMeterAccents, {0, 2, 5, 7});
    final plain = renderClickTrack(onsets);
    final accented = renderClickTrack(
      onsets,
      accentedIndices: changingMeterAccents,
    );
    expect(accented.samples.length, plain.samples.length);
    for (final (i, ms) in onsets.indexed) {
      final sample = ms * 48 + 8;
      expect(
        accented.samples[sample] != plain.samples[sample],
        changingMeterAccents.contains(i),
      );
    }
  });

  test(
    'aksak count-in follows the first bar and leaves the reference intact',
    () {
      for (final (id, groups) in aksakPreviewGroups.entries.map(
        (e) => (e.key, e.value),
      )) {
        final protocol = rhythmConceptPatterns
            .singleWhere((p) => p.exercise.exercise.id == id)
            .exercise
            .protocol;
        final onsets = RhythmReferenceClock.onsetsMs(protocol)!;
        final bar = (protocol.meterNumerator * 60000 / protocol.tempoBpm)
            .round();
        final reference = renderClickTrack(onsets);
        final preview = renderGroupedRhythmPreview(
          onsets,
          groups: groups,
          eighthBpm: protocol.tempoBpm,
        );
        final offset = bar * preview.sampleRateHz ~/ 1000;
        expect(preview.samples.skip(offset), orderedEquals(reference.samples));
        var step = 0;
        for (final group in groups) {
          expect(step, isIn(protocol.rhythmOnsetsBeats));
          final start = (step * 60000 / protocol.tempoBpm).round() * 48;
          expect(preview.samples[start + 4].abs(), greaterThan(0.1));
          expect(preview.samples[start + 2400], 0);
          step += group;
        }
        expect(step, protocol.meterNumerator);
      }
    },
  );
}
