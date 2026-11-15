import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/audio/rhythm_imitation.dart';
import 'package:resonia/domain/audio/rhythm_reference_clock.dart';
import 'package:resonia/domain/content/rhythm_patterns.dart';

void main() {
  test('the ladder climbs one beat at a time from 4 to 16', () {
    final ladder = rhythmLadderPatterns;
    expect(
      [for (final p in ladder) p.exercise.protocol.rhythmOnsetsBeats.length],
      [for (var n = 4; n <= 16; n++) n, for (var n = 10; n <= 16; n++) n],
    );
    final master = ladder.sublist(13);
    expect(master.every((p) => !p.showsBeats), isTrue);
    expect(
      master.every((p) => p.exercise.protocol.maxReferencePlays == 1),
      isTrue,
    );
    expect({
      for (final p in ladder) p.exercise.protocol.rhythmOnsetsBeats.join(','),
    }, hasLength(ladder.length));
    expect(orderedEasyToHard(ladder), ladder);
    final ids = {for (final p in ladder) p.exercise.exercise.id};
    expect(ids, hasLength(ladder.length));
    expect(ladder.first, draftRhythmPatterns.first);
  });

  test('dots show up to the middle level, then the screen stays empty', () {
    for (final p in rhythmLadderPatterns.take(13)) {
      final beats = p.exercise.protocol.rhythmOnsetsBeats.length;
      expect(p.showsBeats, beats <= rhythmLadderLastGuidedBeats);
      expect(p.review, ContentReviewStatus.draftAwaitingEducator);
    }
    expect(rhythmLadderPatterns.where((p) => p.showsBeats), hasLength(7));
  });

  test('every level has a valid clock and gaps wider than two windows', () {
    for (final p in rhythmLadderPatterns) {
      final onsets = RhythmReferenceClock.onsetsMs(p.exercise.protocol)!;
      for (var i = 1; i < onsets.length; i++) {
        expect(
          onsets[i] - onsets[i - 1],
          greaterThan(2 * RhythmImitationOutcome.blindMatchToleranceMs),
        );
      }
    }
  });

  test(
    'blind windows are a little wider and recorded with the result',
    () async {
      final blind = rhythmLadderPatterns.last;
      final onsets = RhythmReferenceClock.onsetsMs(blind.exercise.protocol)!;
      // Every tap 170 ms late after the anchor: outside 160, inside 180.
      final taps = [
        for (final (i, o) in onsets.indexed)
          Duration(
            milliseconds:
                5000 + o + (i == 0 || i == onsets.length - 1 ? 0 : 170),
          ),
      ];
      final strict = await RhythmImitationEvaluator.evaluate(
        protocol: blind.exercise.protocol,
        tapTimestamps: taps,
      );
      final loose = await RhythmImitationEvaluator.evaluate(
        protocol: blind.exercise.protocol,
        tapTimestamps: taps,
        blind: true,
      );
      expect(strict.analysis!.missedCount, greaterThan(0));
      expect(loose.analysis!.missedCount, 0);
      expect(loose.caughtRatio, 1);
      expect(strict.caughtRatio, lessThan(0.5));
      final stored = loose.toResult(
        exercise: blind.exercise,
        sessionId: 's',
        createdAt: DateTime.utc(2026, 11, 15),
      );
      expect(stored.measurements['beatsHidden'], true);
      expect(stored.measurements['matchToleranceMs'], 180);
      final plain = strict.toResult(
        exercise: blind.exercise,
        sessionId: 's',
        createdAt: DateTime.utc(2026, 11, 15),
      );
      expect(plain.measurements.containsKey('beatsHidden'), isFalse);
    },
  );

  test('caught share counts extra taps against the rhythm', () async {
    final p = draftRhythmPatterns.first; // 0/750/1500/2250
    final o = await RhythmImitationEvaluator.evaluate(
      protocol: p.exercise.protocol,
      tapTimestamps: [
        for (final ms in [0, 750, 1100, 1500, 2250]) Duration(milliseconds: ms),
      ],
    );
    expect(o.caughtRatio, closeTo(4 / 5, 1e-9));
  });
}
