/// RANGE-LEADER: the range test's leaderboard, podium places and note medals,
/// shared by the choir board (results singers chose to share) and the device
/// board (the learner's own saved tests).
///
/// Every entry is a measured, progress-eligible range: its low and high notes
/// are the ladder's `bounds`, i.e. notes matched in the same
/// octave. Octave-off, missed and unmeasured takes never reach an entry, so
/// they can never win a place or a medal. The order is the RANGE-04 match
/// score only (user decision K4): width and the top or bottom note never hand
/// out a podium place; they earn their own medals. Draft measurement; not a
/// voice type, a skill grade or a teacher's judgement.
library;

/// A podium place ("derece ödülü"), by match score.
enum RangePlace { gold, silver, bronze }

/// Note medals: the highest top note and the lowest bottom note on a board.
enum RangeMedal { highestNote, lowestNote }

/// A board needs this many entries before anyone gets a podium place, so a
/// lone singer (or a first test) is never first by default.
const rangePodiumMinimum = 3;

/// A note medal needs at least two entries: nobody wins alone.
const rangeMedalMinimum = 2;

/// One measured range on a board. [id] names whose (or which test) it is.
class RangeEntry<T> {
  RangeEntry({
    required this.id,
    required this.lowMidi,
    required this.highMidi,
    required this.matchScore,
  }) {
    if (highMidi <= lowMidi) {
      throw ArgumentError('A range needs two different notes');
    }
    if (matchScore < 0 || matchScore > 100) {
      throw ArgumentError('Match score is 0–100');
    }
  }

  final T id;
  final int lowMidi;
  final int highMidi;
  final int matchScore;

  int get semitones => highMidi - lowMidi;
}

class RangeLeaderRow<T> {
  const RangeLeaderRow(this.entry, this.rank, this.place);
  final RangeEntry<T> entry;

  /// 1-based; equal match scores share the better place (1, 1, 3).
  final int rank;

  /// Null outside the top three or on a board under [rangePodiumMinimum].
  final RangePlace? place;
}

class RangeLeaderboard<T> {
  RangeLeaderboard._(this.rows, this.medals);

  /// Ranks [entries] by match score, best first. Equal scores keep the
  /// order they were given in (the caller's tie order, e.g. names).
  factory RangeLeaderboard.of(List<RangeEntry<T>> entries) {
    final indexed = [for (var i = 0; i < entries.length; i++) (i, entries[i])];
    indexed.sort((a, b) {
      final byScore = b.$2.matchScore.compareTo(a.$2.matchScore);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
    final podium = indexed.length >= rangePodiumMinimum;
    final rows = <RangeLeaderRow<T>>[];
    for (var i = 0; i < indexed.length; i++) {
      final e = indexed[i].$2;
      final rank = i > 0 && indexed[i - 1].$2.matchScore == e.matchScore
          ? rows[i - 1].rank
          : i + 1;
      rows.add(
        RangeLeaderRow(
          e,
          rank,
          podium && rank <= 3 ? RangePlace.values[rank - 1] : null,
        ),
      );
    }
    final medals = <RangeMedal, List<T>>{};
    if (entries.length >= rangeMedalMinimum) {
      final high = entries
          .map((e) => e.highMidi)
          .reduce((a, b) => a > b ? a : b);
      final low = entries.map((e) => e.lowMidi).reduce((a, b) => a < b ? a : b);
      medals[RangeMedal.highestNote] = [
        for (final r in rows)
          if (r.entry.highMidi == high) r.entry.id,
      ];
      medals[RangeMedal.lowestNote] = [
        for (final r in rows)
          if (r.entry.lowMidi == low) r.entry.id,
      ];
    }
    return RangeLeaderboard._(
      List.unmodifiable(rows),
      Map.unmodifiable(medals),
    );
  }

  /// Best first.
  final List<RangeLeaderRow<T>> rows;

  /// Holders of each medal (ties: all of them); empty under
  /// [rangeMedalMinimum] entries.
  final Map<RangeMedal, List<T>> medals;

  RangeLeaderRow<T>? rowOf(T id) =>
      rows.where((r) => r.entry.id == id).firstOrNull;

  /// The medals [id] holds, in [RangeMedal] order.
  List<RangeMedal> medalsOf(T id) => [
    for (final m in RangeMedal.values)
      if (medals[m]?.contains(id) ?? false) m,
  ];
}
