import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/domain/perception/mixed_round.dart';
import 'package:resonia/domain/ranking/daily_challenge.dart';
import 'package:resonia/domain/ranking/ranked_attempt.dart';
import 'package:resonia/domain/ranking/seeded_random.dart';

RankedAttempt _a(int c, int t, int ms, [int minute = 0]) => RankedAttempt(
  correct: c,
  total: t,
  answerMs: ms,
  at: DateTime.utc(2026, 12, 4, 9, minute),
);

ExerciseResult _r({
  MeasurementSource source = MeasurementSource.touch,
  bool valid = true,
  Object? ms = 30000,
}) => ExerciseResult(
  sessionId: 's',
  exerciseId: 'draft-mixed',
  skill: Skill.interval,
  target: const {},
  measurements: {'correct': valid ? 5 : null, 'total': 6, 'totalAnswerMs': ?ms},
  scores: valid
      ? ExerciseScores(
          overall: ScoreMetric.measured(83),
          accuracy: ScoreMetric.measured(83),
          timing: const ScoreMetric.notApplicable(),
          stability: const ScoreMetric.notApplicable(),
          memory: const ScoreMetric.notApplicable(),
        )
      : const ExerciseScores(),
  measurementStatus: valid
      ? MeasurementStatus.valid
      : MeasurementStatus.invalid,
  createdAt: DateTime.utc(2026, 12, 4),
  provenance: MeasurementProvenance(source: source, analyzerVersion: 'x'),
);

void main() {
  group('seeded random', () {
    test('the same seed gives the same numbers, others differ', () {
      List<int> draw(int seed) {
        final r = SeededRandom(seed);
        return [for (var i = 0; i < 20; i++) r.nextInt(1000)];
      }

      expect(draw(42), draw(42));
      expect(draw(42), isNot(draw(43)));
      final r = SeededRandom(7);
      for (var i = 0; i < 1000; i++) {
        expect(r.nextInt(6), inInclusiveRange(0, 5));
        expect(r.nextDouble(), inInclusiveRange(0, 1));
      }
    });

    test('a fixed seed keeps its first values (no silent change)', () {
      // Reference mulberry32(1): 0.6270739405881613, … A change here would
      // move every daily challenge; bump dailyChallengeVersion instead.
      final r = SeededRandom(1);
      expect(
        [for (var i = 0; i < 5; i++) r.nextInt(1000)],
        [627, 2, 527, 981, 968],
      );
      expect(SeededRandom(1).nextDouble(), closeTo(0.6270739405881613, 1e-12));
    });
  });

  group('ranked attempt', () {
    test('accuracy first, then less time, then earlier', () {
      final list = [
        _a(5, 6, 20000),
        _a(6, 6, 50000),
        _a(5, 6, 30000),
        _a(5, 6, 20000, 5),
      ]..sort(compareAttempts);
      expect(
        [for (final a in list) (a.correct, a.answerMs, a.at.minute)],
        [(6, 50000, 0), (5, 20000, 0), (5, 20000, 5), (5, 30000, 0)],
      );
      // Different item counts compare by accuracy.
      expect(compareAttempts(_a(7, 8, 1), _a(6, 6, 1)), greaterThan(0));
    });

    test('only valid touch rounds with answer times are ranked', () {
      expect(RankedAttempt.fromResult(_r())!.answerMs, 30000);
      expect(RankedAttempt.fromResult(_r(valid: false)), isNull);
      expect(
        RankedAttempt.fromResult(_r(source: MeasurementSource.microphone)),
        isNull,
      );
      expect(
        RankedAttempt.fromResult(_r(source: MeasurementSource.mock)),
        isNull,
      );
      expect(RankedAttempt.fromResult(_r(ms: null)), isNull);
    });

    test('JSON round trip and board ids', () {
      final a = _a(5, 6, 31000);
      final b = RankedAttempt.fromJson(a.toJson())!;
      expect(compareAttempts(a, b), 0);
      expect(exerciseBoard('draft-mixed', 'draft-1'), 'ex:draft-mixed:draft-1');
      expect(exerciseBoard('INT-01a', '1'), 'ex:int-01a:1');
      expect(exerciseBoard('bad id', '1'), isNull);
    });
  });

  group('daily challenge', () {
    test('the same items all UTC day for a tier, new items the next', () {
      final morning = DateTime.utc(2026, 12, 4, 0, 5);
      final night = DateTime.utc(2026, 12, 4, 23, 55);
      String items(DateTime d, ChallengeTier t) => [
        for (final i in dailyChallengeRound(d, t).items)
          '${i.kind.name}:${i.interval?.step.name}:${i.interval?.firstHz}'
              ':${i.degree?.degree}:${i.degree?.tonicHz}:${i.scale?.scale.name}',
      ].join('|');
      for (final t in ChallengeTier.values) {
        expect(items(morning, t), items(night, t));
        expect(
          items(morning, t),
          isNot(items(DateTime.utc(2026, 12, 5, 0, 5), t)),
        );
      }
      expect(
        challengeId(morning, ChallengeTier.middle),
        'daily:2026-12-04:orta:v$dailyChallengeVersion',
      );
      expect(
        boardPattern.hasMatch(challengeId(night, ChallengeTier.advanced)),
        isTrue,
      );
    });

    test('tiers follow the level; the first tier asks intervals only', () {
      expect(ChallengeTierInfo.forLevel(1), ChallengeTier.beginner);
      expect(ChallengeTierInfo.forLevel(5), ChallengeTier.beginner);
      expect(ChallengeTierInfo.forLevel(6), ChallengeTier.middle);
      expect(ChallengeTierInfo.forLevel(12), ChallengeTier.advanced);
      expect(ChallengeTierInfo.forLevel(17), ChallengeTier.advanced);
      final day = DateTime.utc(2026, 12, 4);
      final first = dailyChallengeRound(day, ChallengeTier.beginner);
      expect(first.items, hasLength(dailyChallengeItems));
      expect(first.items.every((i) => i.kind == MixedKind.interval), isTrue);
      for (final t in [ChallengeTier.middle, ChallengeTier.advanced]) {
        final r = dailyChallengeRound(day, t);
        expect(r.items, hasLength(dailyChallengeItems));
        for (final k in MixedKind.values) {
          expect(
            r.items.where((i) => i.kind == k).length,
            inInclusiveRange(2, 3),
          );
        }
      }
    });

    test('the result names the challenge and stays a touch round', () {
      final day = DateTime.utc(2026, 12, 4);
      final round = dailyChallengeRound(day, ChallengeTier.middle);
      final r = MixedOutcome(
        round: round,
        answers: [
          for (var i = 0; i < round.items.length; i++) round.correctOf(i),
        ],
        plays: List.filled(round.items.length, 1),
      ).toResult(sessionId: 's', createdAt: day);
      expect(r.target['challengeId'], challengeId(day, ChallengeTier.middle));
      expect(r.exerciseId, 'daily-challenge-orta');
      expect(r.provenance.source, MeasurementSource.touch);
    });
  });

  test('golden: the items of one fixed day per tier', () {
    // Any change to a pool, a generator or the seed moves these. When that
    // happens on purpose, bump dailyChallengeVersion (a new board) and
    // update the values; otherwise two app versions would rank different
    // items on the same board.
    String items(ChallengeTier t) => [
      for (final i in dailyChallengeRound(DateTime.utc(2026, 12, 4), t).items)
        switch (i.kind) {
          MixedKind.interval =>
            'i:${i.interval!.step.name}:'
                '${i.interval!.firstHz.toStringAsFixed(2)}:'
                '${i.interval!.secondHz.toStringAsFixed(2)}',
          MixedKind.degree =>
            'd:${i.degree!.degree}:${i.degree!.tonicHz.toStringAsFixed(2)}:'
                '${i.degree!.contextEnd}',
          MixedKind.scale =>
            's:${i.scale!.scale.name}:${i.scale!.rootHz.toStringAsFixed(2)}',
        },
    ].join(',');
    expect(dailyChallengeVersion, 1);
    expect(
      items(ChallengeTier.beginner),
      'i:perfectFifth:261.63:392.00,i:semitone:392.00:415.31,'
      'i:wholeTone:261.63:293.67,i:majorThird:261.63:329.63,'
      'i:semitone:246.94:261.62,i:perfectFourth:261.63:349.23,'
      'i:minorThird:220.00:261.63,i:wholeTone:293.66:329.62',
    );
    expect(
      items(ChallengeTier.middle),
      'd:0:329.63:4,d:2:293.66:0,i:semitone:277.19:261.63,'
      's:harmonicMinor:392.00,i:perfectFifth:493.89:329.63,d:4:329.63:7,'
      'i:minorThird:311.13:261.63,s:naturalMinor:261.63',
    );
    expect(
      items(ChallengeTier.advanced),
      'i:semitone:164.81:174.61,i:octave:293.66:587.32,d:3:261.63:0,'
      'd:10:349.23:7,d:4:349.23:0,s:lydian:392.00,'
      'i:minorThird:622.25:523.25,s:major:392.00',
    );
  });
}
