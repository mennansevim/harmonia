import 'package:resonia/application/ranking/ranking_backend.dart';
import 'package:resonia/domain/ranking/ranked_attempt.dart';

/// In-memory boards with the server's rules (rankings.sql): best per
/// exercise board, first per daily board, accuracy then time.
class FakeRankingBackend implements RankingBackend {
  RankingProfile? profile;
  final Map<String, Map<String, RankedAttempt>> boards = {};
  final submits = <(String, RankedAttempt)>[];
  final Map<DateTime, int> weeks = {};
  final friendList = <RankingFriend>[];
  String? failWith;

  /// Other learners already on the boards: nickname → attempt.
  void seed(String board, String nickname, RankedAttempt a) =>
      boards.putIfAbsent(board, () => {})[nickname] = a;

  void _check() {
    if (failWith != null) throw RankingError(failWith!);
  }

  @override
  Future<RankingProfile?> me() async {
    _check();
    return profile;
  }

  @override
  Future<RankingProfile> join(String nickname) async {
    _check();
    if (nickname.length < 3) throw const RankingError('nickname_invalid');
    return profile = RankingProfile(nickname: nickname, friendCode: 'ABCD2345');
  }

  @override
  Future<void> leave() async {
    _check();
    profile = null;
    for (final b in boards.values) {
      b.remove('me');
    }
  }

  @override
  Future<void> submit(String board, RankedAttempt a) async {
    _check();
    if (profile == null) throw const RankingError('not_joined');
    submits.add((board, a));
    final b = boards.putIfAbsent(board, () => {});
    final old = b['me'];
    if (board.startsWith('daily:')) {
      b['me'] ??= a;
    } else if (isBetter(a, old)) {
      b['me'] = a;
    }
  }

  @override
  Future<BoardStanding> board(String board, {bool friendsOnly = false}) async {
    _check();
    if (profile == null) throw const RankingError('not_joined');
    final rows =
        (boards[board] ?? {}).entries
            .where(
              (e) =>
                  !friendsOnly ||
                  e.key == 'me' ||
                  friendList.any((f) => f.nickname == e.key),
            )
            .toList()
          ..sort((a, b) => compareAttempts(a.value, b.value));
    final top = [
      for (final (i, e) in rows.indexed)
        BoardEntry(
          rank: i + 1,
          nickname: e.key == 'me' ? profile!.nickname : e.key,
          correct: e.value.correct,
          total: e.value.total,
          answerMs: e.value.answerMs,
          me: e.key == 'me',
        ),
    ];
    final mine = top.where((e) => e.me).firstOrNull;
    return BoardStanding(myRank: mine?.rank, count: top.length, top: top);
  }

  @override
  Future<void> reportWeek(DateTime monday, int xp) async {
    _check();
    weeks[monday] = xp;
  }

  @override
  Future<BoardStanding> week(
    DateTime monday, {
    bool friendsOnly = false,
  }) async {
    _check();
    final xp = weeks[monday] ?? 0;
    return BoardStanding(
      myRank: 1,
      count: 1,
      top: [BoardEntry(rank: 1, nickname: profile!.nickname, xp: xp, me: true)],
    );
  }

  @override
  Future<RankingFriend> addFriend(String code) async {
    _check();
    if (code == profile?.friendCode) throw const RankingError('own_code');
    if (code != 'FRND2345') throw const RankingError('code_unknown');
    final f = const RankingFriend(nickname: 'Bora', friendCode: 'FRND2345');
    friendList.add(f);
    return f;
  }

  @override
  Future<void> removeFriend(String friendCode) async {
    friendList.removeWhere((f) => f.friendCode == friendCode);
  }

  @override
  Future<List<RankingFriend>> friends() async => List.of(friendList);
}
