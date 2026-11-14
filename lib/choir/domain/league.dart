import 'choir.dart';
import 'choir_json.dart';

/// The choir's own weekly league (STRAT-03 Faz 5a), switched on by the
/// conductor: a shared goal of practice days, parts compared by their
/// average, and the week's most regular singer per part. It counts practice
/// days a singer chose to report, never voice quality, and nothing leaves
/// the choir.
class ChoirLeague {
  ChoirLeague({
    required this.choirId,
    required this.enabled,
    required this.goalDays,
  }) {
    if (goalDays < 1 || goalDays > maxGoal) {
      throw ArgumentError('Goal is 1–$maxGoal practice days');
    }
  }

  static const maxGoal = 10000;

  final String choirId;
  final bool enabled;

  /// The whole choir's practice days to reach this week.
  final int goalDays;

  Map<String, Object?> toJson() => {
    'choirId': choirId,
    'enabled': enabled,
    'goalDays': goalDays,
  };

  factory ChoirLeague.fromJson(Map<String, Object?> j) => ChoirLeague(
    choirId: reqId(j, 'choirId'),
    enabled: j['enabled'] == true,
    goalDays: j['goalDays'] is int
        ? j['goalDays'] as int
        : throw const FormatException('goalDays'),
  );
}

/// One singer's report for one week: how many days they practised (a day
/// with at least one answered exercise on their device) and, when they
/// answered listening questions, the share they got right on first try.
class PracticeWeek {
  PracticeWeek({
    required this.choirId,
    required this.memberId,
    required this.weekStart,
    required this.days,
    this.accuracy,
  }) {
    if (choirId.trim().isEmpty || memberId.trim().isEmpty) {
      throw ArgumentError('Practice week needs ids');
    }
    if (days < 0 || days > 7) throw ArgumentError('Days are 0–7');
    if (accuracy != null && (accuracy! < 0 || accuracy! > 100)) {
      throw ArgumentError('Accuracy is 0–100');
    }
    if (weekStart.weekday != DateTime.monday || !weekStart.isUtc) {
      throw ArgumentError('A week starts on a Monday (UTC date)');
    }
  }

  final String choirId;
  final String memberId;

  /// The Monday, as a UTC calendar date.
  final DateTime weekStart;
  final int days;
  final int? accuracy;

  Map<String, Object?> toJson() => {
    'choirId': choirId,
    'memberId': memberId,
    'weekStart': writeTime(weekStart),
    'days': days,
    'accuracy': accuracy,
  };

  factory PracticeWeek.fromJson(Map<String, Object?> j) => PracticeWeek(
    choirId: reqId(j, 'choirId'),
    memberId: reqId(j, 'memberId'),
    weekStart: reqTime(j, 'weekStart'),
    days: j['days'] is int ? j['days'] as int : throw const FormatException(),
    accuracy: j['accuracy'] as int?,
  );
}

/// The Monday of [day]'s local week, as a UTC calendar date.
DateTime weekStartOf(DateTime day) {
  final d = DateTime.utc(day.year, day.month, day.day);
  return d.subtract(Duration(days: d.weekday - DateTime.monday));
}

/// What a singer reports for the week of [now] from their daily record:
/// the local days with answered questions, and first-try accuracy over the
/// week (null with no questions).
({int days, int? accuracy}) weekEvidence(
  DateTime now,
  Map<DateTime, ({int questions, int correct})> byDay,
) {
  final start = weekStartOf(now);
  var days = 0, questions = 0, correct = 0;
  for (final e in byDay.entries) {
    final d = DateTime.utc(e.key.year, e.key.month, e.key.day);
    if (d.isBefore(start) || !d.isBefore(start.add(const Duration(days: 7)))) {
      continue;
    }
    if (e.value.questions > 0) days++;
    questions += e.value.questions;
    correct += e.value.correct;
  }
  return (
    days: days,
    accuracy: questions == 0 ? null : (correct * 100 / questions).round(),
  );
}

/// One part's line in the part league.
class PartStanding {
  const PartStanding(this.part, this.averageDays, this.reporters, this.rank);
  final ChoirPart part;

  /// Average practice days of the part's reporting singers, one decimal.
  final double averageDays;
  final int reporters;
  final int rank;
}

List<(ChoirMember, PracticeWeek)> _rows(
  List<PracticeWeek> weeks,
  List<ChoirMember> members,
  DateTime weekStart,
) => [
  for (final w in weeks)
    if (w.weekStart == weekStart)
      if (members
              .where(
                (m) =>
                    m.choirId == w.choirId &&
                    m.userId == w.memberId &&
                    m.isSinger &&
                    m.part != null,
              )
              .firstOrNull
          case final m?)
        (m, w),
];

/// Parts by their reporters' average practice days this week; a part with
/// no reporter is left out. Equal averages share a place.
List<PartStanding> partLeague({
  required List<PracticeWeek> weeks,
  required List<ChoirMember> members,
  required DateTime weekStart,
}) {
  final byPart = <ChoirPart, List<int>>{};
  for (final (m, w) in _rows(weeks, members, weekStart)) {
    (byPart[m.part!] ??= []).add(w.days);
  }
  final lines =
      [
        for (final e in byPart.entries)
          (
            e.key,
            (e.value.fold(0, (a, b) => a + b) / e.value.length * 10).round() /
                10,
            e.value.length,
          ),
      ]..sort((a, b) {
        final c = b.$2.compareTo(a.$2);
        return c != 0 ? c : a.$1.index.compareTo(b.$1.index);
      });
  final out = <PartStanding>[];
  for (var i = 0; i < lines.length; i++) {
    final rank = i > 0 && lines[i - 1].$2 == lines[i].$2
        ? out[i - 1].rank
        : i + 1;
    out.add(PartStanding(lines[i].$1, lines[i].$2, lines[i].$3, rank));
  }
  return out;
}

/// The week's most regular singer per part: most practice days, then the
/// higher first-try accuracy; ties share the title. A part needs two
/// reporters and the winner at least one day, so nobody wins alone or by
/// doing nothing.
Map<ChoirPart, List<ChoirMember>> weekBest({
  required List<PracticeWeek> weeks,
  required List<ChoirMember> members,
  required DateTime weekStart,
}) {
  final byPart = <ChoirPart, List<(ChoirMember, PracticeWeek)>>{};
  for (final row in _rows(weeks, members, weekStart)) {
    (byPart[row.$1.part!] ??= []).add(row);
  }
  int key(PracticeWeek w) => w.days * 1000 + (w.accuracy ?? -1) + 1;
  final out = <ChoirPart, List<ChoirMember>>{};
  for (final e in byPart.entries) {
    if (e.value.length < 2) continue;
    final best = e.value.map((r) => key(r.$2)).reduce((a, b) => a > b ? a : b);
    if (best < 1000) continue;
    out[e.key] = [
      for (final (m, w) in e.value)
        if (key(w) == best) m,
    ]..sort((a, b) => a.displayName.compareTo(b.displayName));
  }
  return out;
}

/// Practice days the choir's current singers reported this week toward its
/// goal.
int choirDays({
  required List<PracticeWeek> weeks,
  required List<ChoirMember> members,
  required DateTime weekStart,
}) => _rows(weeks, members, weekStart).fold(0, (sum, r) => sum + r.$2.days);
