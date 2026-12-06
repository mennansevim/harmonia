import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/ranking/melody_duel.dart';
import 'package:resonia/trainer/koro/melody_echo.dart';
import 'package:resonia/trainer/ranking/duel_screen.dart';

/// DUEL-01: scores compare by share right only; states follow the two
/// takes and the expiry; the server's rows parse or are dropped.
void main() {
  final created = DateTime.utc(2026, 12, 6, 10);
  MelodyDuel duel({DuelScore? mine, DuelScore? theirs}) => MelodyDuel(
    id: 'd',
    role: DuelRole.challenger,
    nickname: 'Bora',
    melodyId: 'l1-up',
    contentVersion: echoContentVersion,
    createdAt: created,
    expiresAt: created.add(const Duration(days: 7)),
    mine: mine,
    theirs: theirs,
  );

  test('a score is right notes over steps; out of range is refused', () {
    expect(() => DuelScore(right: 4, steps: 3), throwsArgumentError);
    expect(() => DuelScore(right: 0, steps: 0), throwsArgumentError);
    expect(DuelScore.tryNew(2, 31), isNull);
    expect(DuelScore.tryNew(null, 3), isNull);
    expect(DuelScore.tryNew(3, 3)!.right, 3);
  });

  test('compared by share right, with no time tie-break', () {
    final a = DuelScore(right: 3, steps: 4);
    final b = DuelScore(right: 6, steps: 8);
    expect(a.compareTo(b), 0);
    expect(DuelScore(right: 5, steps: 6).compareTo(b), greaterThan(0));
  });

  test('states and outcome', () {
    final now = created.add(const Duration(hours: 1));
    final s = DuelScore(right: 5, steps: 6);
    expect(duel(mine: s).state(now), DuelState.waiting);
    expect(duel(theirs: s).state(now), DuelState.myTurn);
    expect(duel(mine: s).outcome, isNull);
    expect(
      duel(mine: s).state(created.add(const Duration(days: 7))),
      DuelState.expired,
    );
    final done = duel(mine: s, theirs: DuelScore(right: 4, steps: 6));
    expect(
      done.state(created.add(const Duration(days: 30))),
      DuelState.finished,
    );
    expect(done.outcome, DuelOutcome.won);
    expect(duel(mine: s, theirs: s).outcome, DuelOutcome.tie);
  });

  test('a server row parses; a broken row is dropped', () {
    final row = {
      'id': 'x',
      'role': 'opponent',
      'nickname': 'Ada',
      'melodyId': 'l1-up',
      'contentVersion': 'echo-1',
      'createdAt': '2026-12-06T10:00:00+00:00',
      'expiresAt': '2026-12-13T10:00:00+00:00',
      'answeredAt': null,
      'mineRight': null,
      'mineSteps': null,
      'theirsRight': 4,
      'theirsSteps': 5,
    };
    final d = MelodyDuel.fromJson(row)!;
    expect(d.role, DuelRole.opponent);
    expect(d.mine, isNull);
    expect(d.theirs!.right, 4);
    expect(MelodyDuel.fromJson({...row, 'role': 'judge'}), isNull);
    expect(MelodyDuel.fromJson({...row, 'expiresAt': 'soon'}), isNull);
    // An impossible score is not shown as a score.
    expect(MelodyDuel.fromJson({...row, 'theirsRight': 9})!.theirs, isNull);
  });

  test('duel melodies are the echo melodies by id', () {
    expect(duelMelody('l1-up'), isNotNull);
    expect(duelMelody('no-such'), isNull);
  });
}
