import '../perception/mixed_round.dart';
import '../perception/scale_choice.dart';
import '../perception/scale_degree.dart';
import '../perception/step_size.dart';
import 'seeded_random.dart';

/// The daily challenge: one short round a day, the same items for every
/// learner of a tier that day (seeded by the UTC date), so its attempts
/// can be compared. Ranked by accuracy, then answer time; the first
/// attempt of the day is the ranked one, later ones are practice. It is
/// not a level step: it writes nothing to the package ledger and changes
/// no rubric. Its rounds count for the day (streak, XP) like any round.
enum ChallengeTier { beginner, middle, advanced }

extension ChallengeTierInfo on ChallengeTier {
  /// From the highest level the learner has opened: S1–5 beginner (the
  /// intervals they have met), S6–11 middle, S12+ advanced.
  static ChallengeTier forLevel(int levelNumber) => levelNumber >= 12
      ? ChallengeTier.advanced
      : levelNumber >= 6
      ? ChallengeTier.middle
      : ChallengeTier.beginner;

  String get id => switch (this) {
    ChallengeTier.beginner => 'baslangic',
    ChallengeTier.middle => 'orta',
    ChallengeTier.advanced => 'ileri',
  };
}

/// Bump when an item generator or pool changes: a new version is a new
/// board, so different item sets are never compared.
const dailyChallengeVersion = 1;

/// Items per challenge.
const dailyChallengeItems = 8;

/// The UTC calendar day the challenge belongs to.
DateTime challengeDay(DateTime now) {
  final u = now.toUtc();
  return DateTime.utc(u.year, u.month, u.day);
}

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Stable id (and board) of a day's challenge for a tier, e.g.
/// `daily:2026-12-04:orta:v1`.
String challengeId(DateTime day, ChallengeTier tier) =>
    'daily:${_ymd(challengeDay(day))}:${tier.id}:v$dailyChallengeVersion';

/// Seed from the date, tier and version as plain integers (never a string
/// hash, which may differ between runs or platforms).
int challengeSeed(DateTime day, ChallengeTier tier) {
  final d = challengeDay(day);
  final ymd = d.year * 10000 + d.month * 100 + d.day;
  return (ymd * 8 + tier.index) * 64 + dailyChallengeVersion;
}

MixedLevel dailyChallengeLevel(DateTime day, ChallengeTier tier) =>
    switch (tier) {
      ChallengeTier.beginner => MixedLevel(
        exerciseId: 'daily-challenge-${tier.id}',
        intervals: draftIntervalFourthLevel,
        degrees: draftDegree135Level,
        scales: draftScaleMajorMinorLevel,
        kinds: const [MixedKind.interval],
        items: dailyChallengeItems,
        challengeId: challengeId(day, tier),
        contentVersion: 'daily-v$dailyChallengeVersion',
      ),
      ChallengeTier.middle => MixedLevel(
        exerciseId: 'daily-challenge-${tier.id}',
        intervals: draftIntervalSixDownLevel,
        degrees: draftDegreeSevenLevel,
        scales: draftScalePentatonicLevel,
        items: dailyChallengeItems,
        challengeId: challengeId(day, tier),
        contentVersion: 'daily-v$dailyChallengeVersion',
      ),
      ChallengeTier.advanced => MixedLevel(
        exerciseId: 'daily-challenge-${tier.id}',
        intervals: draftIntervalTwelveMixedLevel,
        degrees: draftDegreeAlteredLevel,
        scales: draftScaleNineLevel,
        items: dailyChallengeItems,
        challengeId: challengeId(day, tier),
        contentVersion: 'daily-v$dailyChallengeVersion',
      ),
    };

/// The day's round: identical for every learner of [tier] on that UTC day.
MixedRound dailyChallengeRound(DateTime day, ChallengeTier tier) =>
    MixedRound.generate(
      dailyChallengeLevel(day, tier),
      SeededRandom(challengeSeed(day, tier)),
    );
