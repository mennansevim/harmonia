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
/// - **Ritim / Hafıza:** the clap, rhythm echo and melody echo exercises
///   store only the ladder step reached ("practice progress only"), never a
///   score, so these axes say "not measured yet" and show the step.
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
    this.rangeSemitones,
    this.steps = const [],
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

  /// Last range test span; non-null only for an indicator.
  final int? rangeSemitones;

  final List<PracticeStep> steps;

  /// Week-over-week change in percentage points, when both weeks count.
  int? get weekDelta => thisWeek == null || lastWeek == null
      ? null
      : ((thisWeek! - lastWeek!) * 100).round();
}

/// Builds the four axes in display order (Ses, Ritim, Kulak, Hafıza).
///
/// [earDays] holds one `(correct, answers)` pair per day for the five
/// listening trainers together, newest last; the last 7 are this week and
/// the 7 before last week. [earTotal] is the all-time pair.
List<AxisSummary> skillAxes({
  required ({int correct, int answers}) earTotal,
  required List<({int correct, int answers})> earDays,
  required String? koroRange,
  required int clapLevel,
  required int rhythmEchoLevel,
  required int melodyEchoLevel,
}) => [
  _voice(koroRange),
  _practice(SkillAxis.rhythm, [
    (name: tr('Alkış ritmi', 'Clap-back rhythm'), level: clapLevel),
    (name: tr('Ritim yankısı', 'Rhythm echo'), level: rhythmEchoLevel),
  ]),
  _ear(earTotal, earDays),
  _practice(SkillAxis.memory, [
    (name: tr('Melodi yankısı', 'Melody echo'), level: melodyEchoLevel),
  ]),
];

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
  final thisWeek = window(len <= 7 ? days : days.sublist(len - 7));
  final lastWeek = len <= 7
      ? null
      : window(days.sublist(len < 14 ? 0 : len - 14, len - 7));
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
