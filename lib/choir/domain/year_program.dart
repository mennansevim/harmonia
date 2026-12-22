import 'choir.dart';

part 'year_program_data.dart';

/// One piece of a week's home work. [target] names an existing screen (the
/// exercises tab resolves it); the detail says which metre, step or piece.
class ProgramItem {
  const ProgramItem(this.target, [this.detailTr, this.detailEn]);
  final String target;
  final String? detailTr;
  final String? detailEn;
}

/// One week of the 52-week choir programme (KORO-YIL-01,
/// docs/product/KORO_YILLIK_PROGRAM_2026-12-22.md). A draft suggestion: it is
/// not an assignment, and nothing in it is measured or marked as done.
class ProgramWeek {
  const ProgramWeek(
    this.number, {
    required this.titleTr,
    required this.titleEn,
    required this.aimTr,
    required this.aimEn,
    required this.singing,
    required this.items,
    this.tasks = const {},
  });
  final int number;
  final String titleTr;
  final String titleEn;
  final String aimTr;
  final String aimEn;

  /// False in the voice-rest weeks and the empty summer week.
  final bool singing;
  final List<ProgramItem> items;

  /// The section's own task, Turkish and English.
  final Map<ChoirPart, (String, String)> tasks;

  /// Whether [part]'s task is done with the part card.
  bool taskUsesCard(ChoirPart part) =>
      tasks[part]?.$1.contains('Kart:') ?? false;
}

const List<ProgramWeek> choirYearProgram = _weeks;

/// The Monday of [day]'s week as a UTC date, so day arithmetic never meets a
/// clock change.
DateTime programMonday(DateTime day) {
  final date = DateTime.utc(day.year, day.month, day.day);
  return date.subtract(Duration(days: date.weekday - 1));
}

/// The programme week on [today] for a singer who picked week [chosen] in the
/// week of [chosenOn]: it moves on by itself every Monday. Null past the last
/// week (time to pick again); never before the chosen week.
int? programWeekOn(int chosen, DateTime chosenOn, DateTime today) {
  final days = programMonday(today).difference(programMonday(chosenOn)).inDays;
  final week = chosen + (days < 0 ? 0 : days ~/ 7);
  return week > choirYearProgram.length ? null : week;
}

const _answerKey = 'choirWeek';

/// The singer's current week in [choirId] from the on-device [answers]; null
/// when none was picked, the year is over or the stored value is unreadable.
int? chosenProgramWeek(
  Map<String, Object?> answers,
  String choirId,
  DateTime today,
) {
  final all = answers[_answerKey];
  final mine = all is Map ? all[choirId] : null;
  if (mine is! Map) return null;
  final week = mine['week'];
  final on = DateTime.tryParse('${mine['on']}');
  if (week is! int || on == null) return null;
  if (week < 1 || week > choirYearProgram.length) return null;
  return programWeekOn(week, on, today);
}

/// Stores the pick in [answers]; the caller saves.
void chooseProgramWeek(
  Map<String, Object?> answers,
  String choirId,
  int week,
  DateTime today,
) {
  final all = answers[_answerKey];
  answers[_answerKey] = <String, Object?>{
    if (all is Map)
      for (final e in all.entries) '${e.key}': e.value,
    choirId: {
      'week': week,
      'on': programMonday(today).toIso8601String().substring(0, 10),
    },
  };
}
