import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/ranking/ranking_backend.dart';
import 'package:resonia/application/ranking/ranking_controller.dart';
import 'package:resonia/domain/models/exercise.dart';
import 'package:resonia/domain/models/exercise_result.dart';
import 'package:resonia/domain/models/measurement_provenance.dart';
import 'package:resonia/domain/models/score_metric.dart';
import 'package:resonia/domain/ranking/ranked_attempt.dart';

import '../support/fake_ranking_backend.dart';

var _n = 0;
ExerciseResult _r(
  int correct,
  int ms, {
  int total = 6,
  String id = 'draft-mixed',
}) => ExerciseResult(
  sessionId: 's${_n++}',
  exerciseId: id,
  skill: Skill.interval,
  target: const {},
  measurements: {'correct': correct, 'total': total, 'totalAnswerMs': ms},
  scores: ExerciseScores(
    overall: ScoreMetric.measured(100 * correct / total),
    accuracy: ScoreMetric.measured(100 * correct / total),
    timing: const ScoreMetric.notApplicable(),
    stability: const ScoreMetric.notApplicable(),
    memory: const ScoreMetric.notApplicable(),
  ),
  createdAt: DateTime.now().toUtc(),
  contentVersion: 'draft-1',
  provenance: const MeasurementProvenance(
    source: MeasurementSource.touch,
    analyzerVersion: 'x',
  ),
);

const _board = 'ex:draft-mixed:draft-1';

/// Holds each write until [release], like a slow disk.
class _SlowDisk extends MemoryRankingPersistence {
  final _gate = Completer<void>();
  void release() => _gate.complete();
  @override
  Future<void> write(Map<String, Object?> d) async {
    await _gate.future;
    await super.write(d);
  }
}

const _daily = 'daily:2026-12-04:orta:v1';

void main() {
  late MemoryRankingPersistence disk;
  late FakeRankingBackend server;
  var allowed = true;
  RankingController make() => RankingController(
    persistence: disk,
    backend: server,
    canUseAccount: () => allowed,
    weeklyXp: () => (monday: DateTime(2026, 11, 30), xp: 140),
  );

  setUp(() {
    disk = MemoryRankingPersistence();
    server = FakeRankingBackend();
    allowed = true;
  });

  test('personal best: accuracy first, then time', () {
    final c = make();
    final a = c.record(_r(5, 40000))!;
    expect(a.ranked, isTrue);
    expect(a.improved, isFalse, reason: 'the first round has nothing to beat');
    final worse = c.record(_r(4, 10000))!;
    expect(worse.ranked, isFalse);
    expect(worse.personalBest.correct, 5);
    final faster = c.record(_r(5, 30000))!;
    expect(faster.improved, isTrue);
    expect(c.best[_board]!.answerMs, 30000);
  });

  test('the same round twice is one record', () {
    final c = make();
    final r = _r(5, 40000);
    expect(identical(c.record(r), c.record(r)), isTrue);
  });

  test('a daily challenge ranks only the first attempt of the day', () {
    final c = make();
    final first = c.record(_r(5, 40000, total: 8), dailyChallengeId: _daily)!;
    final again = c.record(_r(8, 20000, total: 8), dailyChallengeId: _daily)!;
    expect(first.ranked, isTrue);
    expect(again.ranked, isFalse);
    expect(c.dailyFirst[_daily]!.correct, 5);
    expect(c.best[_daily]!.correct, 8, reason: 'the best is still kept');
  });

  test('signed out, not allowed or not joined: nothing is sent', () async {
    final c = make();
    allowed = false;
    final rec = c.record(_r(5, 40000))!;
    expect(await c.standingFor(rec), isNull);
    allowed = true;
    expect(await c.standingFor(rec), isNull, reason: 'not joined');
    expect(server.submits, isEmpty);
  });

  test('joined: the ranked attempt is sent, then the standing read', () async {
    server.seed(
      _board,
      'Bora',
      RankedAttempt(
        correct: 6,
        total: 6,
        answerMs: 50000,
        at: DateTime.utc(2026),
      ),
    );
    server.seed(
      _board,
      'Cem',
      RankedAttempt(
        correct: 5,
        total: 6,
        answerMs: 35000,
        at: DateTime.utc(2026),
      ),
    );
    final c = make();
    expect(await c.join('Ada'), isTrue);
    final rec = c.record(_r(5, 30000))!;
    final s = (await c.standingFor(rec))!;
    expect(s.myRank, 2);
    expect(s.count, 3);
    // A worse round later is not sent.
    final worse = c.record(_r(3, 30000))!;
    await c.standingFor(worse);
    expect(server.submits, hasLength(1));
  });

  test('joined after the day\'s first attempt: the first is sent', () async {
    final c = make();
    c.record(_r(5, 40000, total: 8), dailyChallengeId: _daily);
    await c.join('Ada');
    final replay = c.record(_r(8, 20000, total: 8), dailyChallengeId: _daily)!;
    await c.standingFor(replay);
    expect(server.submits.single.$2.correct, 5);
  });

  test('server errors become codes; the result stays on the device', () async {
    final c = make();
    await c.join('Ada');
    server.failWith = 'consent_required';
    final rec = c.record(_r(5, 40000))!;
    expect(await c.standingFor(rec), isNull);
    expect(c.lastError, 'consent_required');
    expect(c.best[_board], isNotNull);
  });

  test('bests and the profile survive a restart; leaving forgets the '
      'profile, not the bests', () async {
    final c = make();
    await c.join('Ada');
    c.record(_r(5, 40000));
    await Future<void>.delayed(Duration.zero);
    final again = make();
    await again.load();
    expect(again.profile!.nickname, 'Ada');
    expect(again.best[_board]!.correct, 5);
    expect(await again.leave(), isTrue);
    expect(again.joined, isFalse);
    final third = make();
    await third.load();
    expect(third.joined, isFalse);
    expect(third.best[_board], isNotNull);
  });

  test(
    'a ranked round also reports this week\'s XP (league stays fresh)',
    () async {
      final c = make();
      await c.join('Ada');
      await c.standingFor(c.record(_r(5, 40000))!);
      expect(server.weeks[DateTime(2026, 11, 30)], 140);
    },
  );

  test('forget (delete my data) removes the record and what was read '
      'from it', () async {
    final c = make();
    await c.join('Ada');
    c.record(_r(5, 40000));
    c.record(_r(4, 30000), dailyChallengeId: _daily);
    await Future<void>.delayed(Duration.zero);
    expect(disk.doc, isNotNull);
    await c.forget();
    expect(disk.doc, isNull);
    expect(c.profile, isNull);
    expect(c.joined, isFalse);
    expect(c.best, isEmpty);
    expect(c.dailyFirst, isEmpty);
    final again = make();
    await again.load();
    expect(again.joined, isFalse);
    expect(again.best, isEmpty);
  });

  test('a write still in flight does not bring the record back after '
      'forget', () async {
    final slow = _SlowDisk();
    final c = RankingController(persistence: slow);
    c.profile = const RankingProfile(nickname: 'Ada', friendCode: 'ABC123');
    c.record(_r(5, 40000));
    final forgetting = c.forget();
    slow.release();
    await forgetting;
    expect(slow.doc, isNull);
  });
}
