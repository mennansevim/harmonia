import 'package:resonia/application/ranking/ranking_backend.dart';
import 'package:resonia/domain/ranking/melody_duel.dart';

/// In-memory duels with the server's rules (melody_duels.sql): friends
/// only, one answer per duel, open seven days, newest first.
class FakeDuelBackend implements DuelBackend {
  FakeDuelBackend({this.friendCodes = const {}});

  /// Friend code → nickname of the learner's friends.
  final Map<String, String> friendCodes;
  final duels = <MelodyDuel>[];
  final answers = <(String, DuelScore)>[];
  String? failWith;
  var _next = 0;
  DateTime now = DateTime.now().toUtc();

  void _check() {
    if (failWith != null) throw RankingError(failWith!);
  }

  /// A duel a friend sent: their score, my turn.
  MelodyDuel seedIncoming(String nickname, String melodyId, DuelScore theirs) {
    final d = MelodyDuel(
      id: 'in-${_next++}',
      role: DuelRole.opponent,
      nickname: nickname,
      melodyId: melodyId,
      contentVersion: 'echo-1',
      createdAt: now,
      expiresAt: now.add(const Duration(days: 7)),
      theirs: theirs,
    );
    duels.insert(0, d);
    return d;
  }

  @override
  Future<String> create({
    required String friendCode,
    required String melodyId,
    required String contentVersion,
    required DuelScore score,
  }) async {
    _check();
    final nick = friendCodes[friendCode];
    if (nick == null) throw const RankingError('not_friends');
    final d = MelodyDuel(
      id: 'out-${_next++}',
      role: DuelRole.challenger,
      nickname: nick,
      melodyId: melodyId,
      contentVersion: contentVersion,
      createdAt: now,
      expiresAt: now.add(const Duration(days: 7)),
      mine: score,
    );
    duels.insert(0, d);
    return d.id;
  }

  @override
  Future<void> answer(String duelId, DuelScore score) async {
    _check();
    final i = duels.indexWhere(
      (d) => d.id == duelId && d.role == DuelRole.opponent && d.mine == null,
    );
    if (i < 0) throw const RankingError('duel_closed');
    final d = duels[i];
    answers.add((duelId, score));
    duels[i] = MelodyDuel(
      id: d.id,
      role: d.role,
      nickname: d.nickname,
      melodyId: d.melodyId,
      contentVersion: d.contentVersion,
      createdAt: d.createdAt,
      expiresAt: d.expiresAt,
      mine: score,
      theirs: d.theirs,
    );
  }

  @override
  Future<void> decline(String duelId) async {
    _check();
    duels.removeWhere(
      (d) => d.id == duelId && d.role == DuelRole.opponent && d.mine == null,
    );
  }

  @override
  Future<List<MelodyDuel>> list() async {
    _check();
    return List.of(duels);
  }
}
