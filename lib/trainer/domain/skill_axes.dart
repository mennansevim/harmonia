import '../../domain/lang.dart';

/// ADR-047 four-axis summary on the Progress tab: Ses, Ritim, Kulak, Hafıza.
///
/// Each axis keeps its own source and status. Sources are never averaged
/// into one number: tapped listening answers, the experimental microphone
/// range test and the practice ladders of the clap/echo exercises measure
/// different things with different confidence.
///
/// - **Kulak:** the five tap-based listening trainers. First-try accuracy,
///   shown only after [axisAnswerFloor] answers.
/// - **Ses:** the range test's last semitone span. An indicator only
///   (ADR-045); physical-device accuracy is not verified.
/// - **Ritim / Hafıza (ADR-049):** each eligible microphone round of the
///   clap rhythm (Ritim) and melody echo (Hafıza) keeps its match rate per
///   day. With rounds the axis is an indicator (device accuracy not
///   verified): the mean match rate over [earSummaryDays] days, with week
///   and month changes. The tap-based rhythm echo stays a ladder step, never
///   mixed into the microphone number. Without rounds the axis falls back to
///   the ladder steps ("practice progress only").
enum SkillAxis { voice, rhythm, ear, memory }

enum AxisSource { tap, microphone, practiceLadder }

enum AxisStatus {
  /// Enough first-try answers for an accuracy.
  measured,

  /// Some answers, fewer than [axisAnswerFloor].
  notEnoughData,

  /// A microphone result that is not a validated measurement.
  indicator,

  /// Only practice ladder steps exist; no measurement by design.
  practiceOnly,

  /// Nothing recorded for this axis.
  none,
}

/// Same floor as the skill map: fewer answers say nothing about a skill.
const axisAnswerFloor = 10;

/// Fewest microphone rounds in a window before its match rate is shown.
/// A display floor only; it is not a pass mark or rubric.
const axisRoundFloor = 3;

/// One day of microphone rounds: the sum of round match rates in whole
/// percent and the number of rounds.
typedef RoundDay = ({int percentSum, int rounds});

/// Weeks on the ear trend chart.
const earTrendWeeks = 8;

/// Days of daily ear evidence the summary reads (two 30-day months).
const earSummaryDays = 60;

/// One practice ladder under an axis: its name and the step reached
/// (0-based, as stored; 0 = nothing unlocked yet).
typedef PracticeStep = ({String name, int level});

class AxisSummary {
  const AxisSummary({
    required this.axis,
    required this.source,
    required this.status,
    this.accuracy,
    this.answers = 0,
    this.thisWeek,
    this.lastWeek,
    this.thisMonth,
    this.lastMonth,
    this.weeks = const [],
    this.rangeSemitones,
    this.steps = const [],
    this.rounds = 0,
  });

  final SkillAxis axis;
  final AxisSource source;
  final AxisStatus status;

  /// First-try accuracy 0–1; non-null only when [status] is measured.
  final double? accuracy;
  final int answers;

  /// First-try accuracy over the last 7 days and the 7 before; each null
  /// below [axisAnswerFloor] answers in its window.
  final double? thisWeek;
  final double? lastWeek;

  /// Same over the last 30 days and the 30 before.
  final double? thisMonth;
  final double? lastMonth;

  /// Weekly first-try accuracy, oldest first (null = under the floor).
  final List<double?> weeks;

  /// Last range test span; non-null only for an indicator.
  final int? rangeSemitones;

  final List<PracticeStep> steps;

  /// Microphone rounds behind [accuracy] for the Ritim/Hafıza indicators.
  final int rounds;

  /// Week-over-week change in percentage points, when both weeks count.
  int? get weekDelta => thisWeek == null || lastWeek == null
      ? null
      : ((thisWeek! - lastWeek!) * 100).round();

  /// Month-over-month change in percentage points, when both months count.
  int? get monthDelta => thisMonth == null || lastMonth == null
      ? null
      : ((thisMonth! - lastMonth!) * 100).round();
}

/// Builds the four axes in display order (Ses, Ritim, Kulak, Hafıza).
///
/// [earDays] holds one `(correct, answers)` pair per day for the five
/// listening trainers together, newest last; the last 7 are this week and
/// the 7 before last week, the last 30 this month and the 30 before last
/// month. [earTotal] is the all-time pair.
List<AxisSummary> skillAxes({
  required ({int correct, int answers}) earTotal,
  required List<({int correct, int answers})> earDays,
  required String? koroRange,
  required int clapLevel,
  required int rhythmEchoLevel,
  required int melodyEchoLevel,
  List<RoundDay> clapDays = const [],
  List<RoundDay> melodyDays = const [],
}) => [
  _voice(koroRange),
  _rounds(SkillAxis.rhythm, clapDays, [
    (name: tr('Alkış ritmi', 'Clap-back rhythm'), level: clapLevel),
    (name: tr('Ritim yankısı', 'Rhythm echo'), level: rhythmEchoLevel),
  ]),
  _ear(earTotal, earDays),
  _rounds(SkillAxis.memory, melodyDays, [
    (name: tr('Melodi yankısı', 'Melody echo'), level: melodyEchoLevel),
  ]),
];

/// ADR-049: microphone rounds make the axis an indicator; without any it
/// keeps the ladder steps.
AxisSummary _rounds(
  SkillAxis axis,
  List<RoundDay> days,
  List<PracticeStep> steps,
) {
  final total = days.fold(0, (s, d) => s + d.rounds);
  if (total == 0) return _practice(axis, steps);
  double? window(Iterable<RoundDay> d) {
    final n = d.fold(0, (s, e) => s + e.rounds);
    if (n < axisRoundFloor) return null;
    return d.fold(0, (s, e) => s + e.percentSum) / n / 100;
  }

  final len = days.length;
  List<RoundDay> span(int from, int to) => days.sublist(
    len - to < 0 ? 0 : len - to,
    len - from < 0 ? 0 : len - from,
  );
  return AxisSummary(
    axis: axis,
    source: AxisSource.microphone,
    status: AxisStatus.indicator,
    accuracy: window(days),
    thisWeek: window(span(0, 7)),
    lastWeek: len <= 7 ? null : window(span(7, 14)),
    thisMonth: window(span(0, 30)),
    lastMonth: len <= 30 ? null : window(span(30, 60)),
    rounds: total,
    steps: steps,
  );
}

AxisSummary _ear(
  ({int correct, int answers}) total,
  List<({int correct, int answers})> days,
) {
  double? window(Iterable<({int correct, int answers})> d) {
    final n = d.fold(0, (s, e) => s + e.answers);
    if (n < axisAnswerFloor) return null;
    return d.fold(0, (s, e) => s + e.correct) / n;
  }

  final len = days.length;
  List<({int correct, int answers})> span(int from, int to) => days.sublist(
    len - to < 0 ? 0 : len - to,
    len - from < 0 ? 0 : len - from,
  );
  final thisWeek = window(span(0, 7));
  final lastWeek = len <= 7 ? null : window(span(7, 14));
  final thisMonth = window(span(0, 30));
  final lastMonth = len <= 30 ? null : window(span(30, 60));
  final weeks = [
    for (var w = earTrendWeeks - 1; w >= 0; w--)
      len <= w * 7 ? null : window(span(w * 7, w * 7 + 7)),
  ];
  final n = total.answers;
  return AxisSummary(
    axis: SkillAxis.ear,
    source: AxisSource.tap,
    status: n == 0
        ? AxisStatus.none
        : n < axisAnswerFloor
        ? AxisStatus.notEnoughData
        : AxisStatus.measured,
    accuracy: n < axisAnswerFloor ? null : total.correct / n,
    answers: n,
    thisWeek: thisWeek,
    lastWeek: lastWeek,
    thisMonth: thisMonth,
    lastMonth: lastMonth,
    weeks: weeks,
  );
}

AxisSummary _voice(String? koroRange) {
  final parts = koroRange?.split('-').map(int.tryParse).toList();
  final span =
      parts != null &&
          parts.length == 2 &&
          parts[0] != null &&
          parts[1] != null &&
          parts[1]! > parts[0]!
      ? parts[1]! - parts[0]!
      : null;
  return AxisSummary(
    axis: SkillAxis.voice,
    source: AxisSource.microphone,
    status: span == null ? AxisStatus.none : AxisStatus.indicator,
    rangeSemitones: span,
  );
}

AxisSummary _practice(SkillAxis axis, List<PracticeStep> steps) => AxisSummary(
  axis: axis,
  source: AxisSource.practiceLadder,
  status: steps.any((s) => s.level > 0)
      ? AxisStatus.practiceOnly
      : AxisStatus.none,
  steps: steps,
);

extension SkillAxisInfo on SkillAxis {
  String get title => switch (this) {
    SkillAxis.voice => tr('Ses', 'Voice'),
    SkillAxis.rhythm => tr('Ritim', 'Rhythm'),
    SkillAxis.ear => tr('Kulak', 'Ear'),
    SkillAxis.memory => tr('Hafıza', 'Memory'),
  };
}

/// Deterministic "this week" lines for the Progress tab, one per axis with
/// data this week. Each line names its own source; nothing is merged into
/// one number, and an axis without a value this week is left out rather
/// than shown as zero. Empty when nothing was measured this week.
List<String> weeklyReport(List<AxisSummary> axes) {
  String signed(int d) => d > 0 ? '+$d' : '$d';
  String pct(double v) => '%${(v * 100).round()}';
  String pctEn(double v) => '${(v * 100).round()}%';
  final out = <String>[];
  for (final a in axes) {
    final w = a.thisWeek;
    if (w == null) continue;
    final change = a.weekDelta;
    final vs = change == null
        ? ''
        : tr(
            ' (geçen haftaya göre ${signed(change)} puan)',
            ' (${signed(change)} pts on last week)',
          );
    out.add(switch (a.source) {
      AxisSource.tap => tr(
        '${a.axis.title}: ilk denemede ${pct(w)}$vs · dokunmalı cevaplar',
        '${a.axis.title}: ${pctEn(w)} first try$vs · tapped answers',
      ),
      _ => tr(
        '${a.axis.title}: eşleşme ${pct(w)}$vs · mikrofon, gösterge',
        '${a.axis.title}: match ${pctEn(w)}$vs · microphone, indicator',
      ),
    });
  }
  return out;
}
