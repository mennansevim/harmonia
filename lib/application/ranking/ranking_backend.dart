import '../../domain/ranking/ranked_attempt.dart';

/// The shared boards need the `rank_*` functions on the server
/// (supabase/migrations/20261204120000_rankings.sql, applied to the remote
/// project on 2026-12-04). Builds have them on; a build pointed at a server
/// without that migration turns them off with
/// `--dart-define=RANKINGS_SERVER=false`, so it never shows a join button
/// that cannot work. With no server configured the boards stay off anyway.
const rankingsServerEnabled = bool.fromEnvironment(
  'RANKINGS_SERVER',
  defaultValue: true,
);

/// The learner's public face on the boards: a nickname they chose and a
/// code friends add them with. Nothing else about them is shown.
class RankingProfile {
  const RankingProfile({required this.nickname, required this.friendCode});
  final String nickname;
  final String friendCode;
}

class RankingFriend {
  const RankingFriend({required this.nickname, required this.friendCode});
  final String nickname;
  final String friendCode;
}

/// One row of a board. For an exercise board [correct]/[total]/[answerMs]
/// hold the attempt; for the weekly league [xp] holds the week's XP.
class BoardEntry {
  const BoardEntry({
    required this.rank,
    required this.nickname,
    this.correct,
    this.total,
    this.answerMs,
    this.xp,
    this.me = false,
    this.friend = false,
  });
  final int rank;
  final String nickname;
  final int? correct;
  final int? total;
  final int? answerMs;
  final int? xp;
  final bool me;
  final bool friend;
}

/// Where the learner stands among those who tried: "4. / 27 kişi".
class BoardStanding {
  const BoardStanding({
    required this.myRank,
    required this.count,
    required this.top,
  });

  /// Null when the learner has no attempt on this board.
  final int? myRank;
  final int count;

  /// The first few rows, then the learner's own row if it is further down.
  final List<BoardEntry> top;
}

/// Errors the server can return, as stable codes.
class RankingError implements Exception {
  const RankingError(this.code);

  /// not_signed_in | consent_required | not_joined | nickname_invalid |
  /// nickname_taken | code_unknown | own_code | implausible | out_of_window
  /// | offline
  final String code;
  @override
  String toString() => 'RankingError($code)';
}

/// The shared boards. Every call is the signed-in learner's own; the
/// server enforces consent, joining and plausibility (`rankings.sql`).
abstract interface class RankingBackend {
  Future<RankingProfile?> me();
  Future<RankingProfile> join(String nickname);

  /// Leaves the boards: every score, week, friendship and the profile go.
  Future<void> leave();

  /// Exercise boards keep the best attempt; a daily board only the first.
  Future<void> submit(String board, RankedAttempt attempt);
  Future<BoardStanding> board(String board, {bool friendsOnly = false});

  /// This week's (Monday, local) XP; a week can be reported again, never
  /// one older than last week.
  Future<void> reportWeek(DateTime monday, int xp);
  Future<BoardStanding> week(DateTime monday, {bool friendsOnly = false});

  Future<RankingFriend> addFriend(String code);
  Future<void> removeFriend(String friendCode);
  Future<List<RankingFriend>> friends();
}
