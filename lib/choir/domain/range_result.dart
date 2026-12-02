import '../../trainer/domain/range_leaderboard.dart';
import 'choir.dart';
import 'choir_json.dart';

/// A singer's own range test result, shared with one choir (STRAT-03 Faz
/// 3.3). It is the singer's choice: nothing is sent until they share it and
/// unsharing removes it. Only a microphone test may be shared.
///
/// [matchScore] is the RANGE-04 match score (how precisely the reached notes
/// were matched), unchanged; the range itself is descriptive (user decision
/// K4, 14 November 2026: the board ranks by the match score by default and
/// width never enters that score). Not a voice type, not a skill grade.
class SharedRange {
  SharedRange({
    required this.choirId,
    required this.memberId,
    required this.lowMidi,
    required this.highMidi,
    required this.matchScore,
    required this.modelVersion,
    required this.measuredAt,
  }) {
    if (choirId.trim().isEmpty || memberId.trim().isEmpty) {
      throw ArgumentError('Shared range needs ids');
    }
    if (lowMidi < minMidi || highMidi > maxMidi || highMidi <= lowMidi) {
      throw ArgumentError(
        'Range must be two different notes in $minMidi–'
        '$maxMidi',
      );
    }
    if (matchScore < 0 || matchScore > 100) {
      throw ArgumentError('Match score is 0–100');
    }
    if (modelVersion.trim().isEmpty || modelVersion.length > 20) {
      throw ArgumentError('Model version is required');
    }
  }

  /// C1 and C7: wider than any sung range, narrow enough to catch garbage.
  static const minMidi = 24;
  static const maxMidi = 96;

  final String choirId;
  final String memberId;
  final int lowMidi;
  final int highMidi;
  final int matchScore;

  /// The score formula (`match-1`); other versions are not compared.
  final String modelVersion;

  /// UTC.
  final DateTime measuredAt;

  int get semitones => highMidi - lowMidi;

  Map<String, Object?> toJson() => {
    'choirId': choirId,
    'memberId': memberId,
    'lowMidi': lowMidi,
    'highMidi': highMidi,
    'matchScore': matchScore,
    'modelVersion': modelVersion,
    'measuredAt': writeTime(measuredAt),
  };

  factory SharedRange.fromJson(Map<String, Object?> json) => SharedRange(
    choirId: reqId(json, 'choirId'),
    memberId: reqId(json, 'memberId'),
    lowMidi: _int(json, 'lowMidi'),
    highMidi: _int(json, 'highMidi'),
    matchScore: _int(json, 'matchScore'),
    modelVersion: json['modelVersion'] is String
        ? json['modelVersion'] as String
        : throw const FormatException('modelVersion'),
    measuredAt: reqTime(json, 'measuredAt'),
  );

  static int _int(Map<String, Object?> json, String key) {
    final v = json[key];
    if (v is int) return v;
    throw FormatException(key);
  }
}

/// What the board is ordered by. [match] is the default (K4).
enum RangeSort { match, width, highest, lowest }

/// One row of the board.
class RangeStanding {
  const RangeStanding(this.member, this.result, this.rank);
  final ChoirMember member;
  final SharedRange result;

  /// 1-based; equal values share the better place (1, 1, 3).
  final int rank;
}

int _valueOf(SharedRange r, RangeSort sort) => switch (sort) {
  RangeSort.match => r.matchScore,
  RangeSort.width => r.semitones,
  RangeSort.highest => r.highMidi,
  // Lower is "more" for the lowest note.
  RangeSort.lowest => -r.lowMidi,
};

/// The choir's board: current singers' results of [modelVersion], optionally
/// one [part], best first by [sort]. Ties keep a stable name order.
List<RangeStanding> rangeBoard({
  required List<SharedRange> results,
  required List<ChoirMember> members,
  required String modelVersion,
  RangeSort sort = RangeSort.match,
  ChoirPart? part,
}) {
  final rows = <(ChoirMember, SharedRange)>[];
  for (final r in results) {
    if (r.modelVersion != modelVersion) continue;
    final m = members
        .where(
          (m) => m.choirId == r.choirId && m.userId == r.memberId && m.isSinger,
        )
        .firstOrNull;
    if (m == null || (part != null && m.part != part)) continue;
    rows.add((m, r));
  }
  rows.sort((a, b) {
    final byValue = _valueOf(b.$2, sort).compareTo(_valueOf(a.$2, sort));
    return byValue != 0
        ? byValue
        : a.$1.displayName.compareTo(b.$1.displayName);
  });
  final out = <RangeStanding>[];
  for (var i = 0; i < rows.length; i++) {
    final value = _valueOf(rows[i].$2, sort);
    final rank = i > 0 && _valueOf(rows[i - 1].$2, sort) == value
        ? out[i - 1].rank
        : i + 1;
    out.add(RangeStanding(rows[i].$1, rows[i].$2, rank));
  }
  return out;
}

/// The badges of one part, each naming who holds it (ties: all of them).
enum RangeBadge {
  /// Highest match score.
  cleanest,

  /// Widest range.
  widest,

  /// Highest top note (sopranos and tenors).
  highest,

  /// Lowest bottom note (altos and basses).
  lowest,
}

/// Per part, the badges and their holders. A badge needs at least two
/// singers of the part on the board, so nobody wins alone.
Map<ChoirPart, Map<RangeBadge, List<ChoirMember>>> rangeBadges({
  required List<SharedRange> results,
  required List<ChoirMember> members,
  required String modelVersion,
}) {
  final out = <ChoirPart, Map<RangeBadge, List<ChoirMember>>>{};
  for (final part in ChoirPart.values) {
    List<ChoirMember> top(RangeSort sort) => [
      for (final s in rangeBoard(
        results: results,
        members: members,
        modelVersion: modelVersion,
        sort: sort,
        part: part,
      ))
        if (s.rank == 1) s.member,
    ];
    final board = rangeBoard(
      results: results,
      members: members,
      modelVersion: modelVersion,
      part: part,
    );
    if (board.length < 2) continue;
    final high = part == ChoirPart.soprano || part == ChoirPart.tenor;
    out[part] = {
      RangeBadge.cleanest: top(RangeSort.match),
      RangeBadge.widest: top(RangeSort.width),
      if (high) RangeBadge.highest: top(RangeSort.highest),
      if (!high) RangeBadge.lowest: top(RangeSort.lowest),
    };
  }
  return out;
}

/// RANGE-LEADER: the whole choir's podium (match score, K4) and the
/// choir-wide highest and lowest note medals, keyed by member id. [board]
/// is a match-ordered [rangeBoard] (names break ties), so the ranks agree.
/// The per-part [RangeBadge]s stay as they are.
RangeLeaderboard<String> rangeLeaderboardOf(List<RangeStanding> board) =>
    RangeLeaderboard.of([
      for (final s in board)
        RangeEntry(
          id: s.member.userId,
          lowMidi: s.result.lowMidi,
          highMidi: s.result.highMidi,
          matchScore: s.result.matchScore,
        ),
    ]);
