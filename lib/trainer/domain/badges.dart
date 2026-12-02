/// Practice badges (STRAT-03 Faz 3.4): each one names a thing the learner
/// did, read from their own record on this device. They count practice and
/// finished steps, never skill, voice quality or a teacher's judgement; an
/// opened app, a played demo or an invalid recording earns nothing because
/// none of those reach the record. Nothing is sent anywhere.
enum PracticeBadge {
  streak3(3),
  streak7(7),
  streak14(14),
  streak30(30),
  streak100(100),
  days10(10),
  days50(50),
  days100(100),
  lesson1(1),
  lessons10(10),
  rangeMeasured(1),

  /// Two levels passed (level 3 reached).
  echo3(2),
  clap3(2),

  /// A choir singer practised the last part step ("part missing").
  partSolo(1),

  /// Top three by match score on a shared choir range board of three or
  /// more singers (RANGE-LEADER "derece ödülü"). Never from the device
  /// board: a learner's first test is always first among their own.
  rangePodium(1),

  /// Highest top note or lowest bottom note on a shared choir range board.
  rangeNoteMedal(1);

  const PracticeBadge(this.goal);

  /// How much of the badge's own measure earns it.
  final int goal;
}

/// What the badges are read from: plain counts, so the rules are testable
/// without a store.
class BadgeEvidence {
  const BadgeEvidence({
    required this.bestStreak,
    required this.activeDays,
    required this.finishedLessons,
    required this.rangeMeasured,
    required this.echoLevel,
    required this.clapLevel,
    this.partSolo = false,
    this.rangePodium = false,
    this.rangeNoteMedal = false,
  });
  final int bestStreak;
  final int activeDays;
  final int finishedLessons;
  final bool rangeMeasured;

  /// Levels passed (the store's 0-based level index).
  final int echoLevel;
  final int clapLevel;
  final bool partSolo;
  final bool rangePodium;
  final bool rangeNoteMedal;
}

class BadgeState {
  const BadgeState(this.badge, this.progress);
  final PracticeBadge badge;

  /// Toward [PracticeBadge.goal], capped at it.
  final int progress;
  bool get earned => progress >= badge.goal;
}

/// Every badge with its progress; earned ones first, then the closest.
List<BadgeState> practiceBadges(BadgeEvidence e) {
  int of(PracticeBadge b) => switch (b) {
    PracticeBadge.streak3 ||
    PracticeBadge.streak7 ||
    PracticeBadge.streak14 ||
    PracticeBadge.streak30 ||
    PracticeBadge.streak100 => e.bestStreak,
    PracticeBadge.days10 ||
    PracticeBadge.days50 ||
    PracticeBadge.days100 => e.activeDays,
    PracticeBadge.lesson1 || PracticeBadge.lessons10 => e.finishedLessons,
    PracticeBadge.rangeMeasured => e.rangeMeasured ? 1 : 0,
    PracticeBadge.echo3 => e.echoLevel,
    PracticeBadge.clap3 => e.clapLevel,
    PracticeBadge.partSolo => e.partSolo ? 1 : 0,
    PracticeBadge.rangePodium => e.rangePodium ? 1 : 0,
    PracticeBadge.rangeNoteMedal => e.rangeNoteMedal ? 1 : 0,
  };
  final all = [
    for (final b in PracticeBadge.values) BadgeState(b, of(b).clamp(0, b.goal)),
  ];
  all.sort((a, b) {
    if (a.earned != b.earned) return a.earned ? -1 : 1;
    final ra = a.progress / a.badge.goal;
    final rb = b.progress / b.badge.goal;
    if (ra != rb) return rb.compareTo(ra);
    return a.badge.index.compareTo(b.badge.index);
  });
  return all;
}

/// The most active days in one run of consecutive calendar days in
/// [activeDays] (local dates; time of day ignored, duplicates harmless).
/// [bridges] (quiet days, DESIGN-29) keep a run going but add nothing.
int bestStreakOf(
  Iterable<DateTime> activeDays, {
  Iterable<DateTime> bridges = const [],
}) {
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final active = {for (final d in activeDays) day(d)};
  final all = {...active, for (final d in bridges) day(d)}.toList()..sort();
  var best = 0, run = 0;
  DateTime? prev;
  for (final d in all) {
    if (prev == null || d.difference(prev).inDays != 1) run = 0;
    if (active.contains(d)) run++;
    if (run > best) best = run;
    prev = d;
  }
  return best;
}
