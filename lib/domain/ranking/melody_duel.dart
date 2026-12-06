/// A turn-based melody duel between two friends (DUEL-01). Both sing the
/// same echo melody, each placed in their own range; each side's first
/// measured take is its score. Only the two integers of [DuelScore] are
/// shared, never audio. It is a microphone indicator not verified on a
/// device: it is never on a board and changes no level, rubric, XP or
/// mastery.
library;

/// Notes sung right over the steps of the alignment: missing, wrong-pitch,
/// wrong-octave and extra notes all count against it.
class DuelScore {
  DuelScore({required this.right, required this.steps}) {
    if (steps < 1 || steps > 30 || right < 0 || right > steps) {
      throw ArgumentError('Invalid duel score');
    }
  }
  final int right;
  final int steps;

  /// Same as [DuelScore.new] but null for values the server would refuse.
  static DuelScore? tryNew(int? right, int? steps) {
    if (right == null || steps == null) return null;
    if (steps < 1 || steps > 30 || right < 0 || right > steps) return null;
    return DuelScore(right: right, steps: steps);
  }

  /// Positive when this score is better: by share right, no time
  /// tie-break (a sung take has no answer time to compare).
  int compareTo(DuelScore other) =>
      (right * other.steps).compareTo(other.right * steps);
}

enum DuelRole { challenger, opponent }

enum DuelState {
  /// I sent it; the friend has not sung yet.
  waiting,

  /// I was challenged and have not sung yet.
  myTurn,

  /// Both sang.
  finished,

  /// Seven days passed without the second take.
  expired,
}

enum DuelOutcome { won, lost, tie }

class MelodyDuel {
  const MelodyDuel({
    required this.id,
    required this.role,
    required this.nickname,
    required this.melodyId,
    required this.contentVersion,
    required this.createdAt,
    required this.expiresAt,
    this.mine,
    this.theirs,
  });

  final String id;
  final DuelRole role;

  /// The other learner's nickname.
  final String nickname;
  final String melodyId;
  final String contentVersion;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DuelScore? mine;
  final DuelScore? theirs;

  DuelState state(DateTime now) {
    if (mine != null && theirs != null) return DuelState.finished;
    if (!now.isBefore(expiresAt)) return DuelState.expired;
    return mine == null ? DuelState.myTurn : DuelState.waiting;
  }

  DuelOutcome? get outcome {
    final a = mine, b = theirs;
    if (a == null || b == null) return null;
    final c = a.compareTo(b);
    return c > 0
        ? DuelOutcome.won
        : c < 0
        ? DuelOutcome.lost
        : DuelOutcome.tie;
  }

  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v)?.toUtc() : null;

  static int? _int(Object? v) => v is int ? v : (v is num ? v.toInt() : null);

  /// One row of `duel_list`; null when a field is missing or out of range.
  static MelodyDuel? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], nick = json['nickname'];
    final melody = json['melodyId'], version = json['contentVersion'];
    final role = switch (json['role']) {
      'challenger' => DuelRole.challenger,
      'opponent' => DuelRole.opponent,
      _ => null,
    };
    final created = _date(json['createdAt']);
    final expires = _date(json['expiresAt']);
    if (id is! String ||
        nick is! String ||
        melody is! String ||
        version is! String ||
        role == null ||
        created == null ||
        expires == null) {
      return null;
    }
    return MelodyDuel(
      id: id,
      role: role,
      nickname: nick,
      melodyId: melody,
      contentVersion: version,
      createdAt: created,
      expiresAt: expires,
      mine: DuelScore.tryNew(_int(json['mineRight']), _int(json['mineSteps'])),
      theirs: DuelScore.tryNew(
        _int(json['theirsRight']),
        _int(json['theirsSteps']),
      ),
    );
  }
}

/// The duels, signed in and joined (`melody_duels.sql`). Errors are
/// `RankingError` codes: not_friends | duel_closed | too_many |
/// implausible | code_unknown | not_joined | offline ...
abstract interface class DuelBackend {
  /// Sends a duel the challenger has already sung; returns its id.
  Future<String> create({
    required String friendCode,
    required String melodyId,
    required String contentVersion,
    required DuelScore score,
  });

  /// The opponent's one take.
  Future<void> answer(String duelId, DuelScore score);

  /// The opponent turns a duel down.
  Future<void> decline(String duelId);

  /// The last 30 days, newest first.
  Future<List<MelodyDuel>> list();
}
