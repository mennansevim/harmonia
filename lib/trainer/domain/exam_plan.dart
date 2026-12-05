import '../../domain/lang.dart';
import 'progress_insight.dart';
import 'trainers.dart';

/// P5 exam path: an optional exam date and an optional study area the
/// learner picks, and the week's study focus derived from them and from
/// existing evidence. Deterministic: no new metric, no score, no estimate of
/// exam readiness. The focus is a suggestion on Today; it never changes when
/// the day counts as done.
enum ExamFocus { melody, transitions, rhythm, singleTone, ear, piece, mock }

extension ExamFocusInfo on ExamFocus {
  String get id => name;

  static ExamFocus? fromId(Object? id) =>
      id is String ? ExamFocus.values.asNameMap()[id] : null;

  String get title => switch (this) {
    ExamFocus.melody => tr('Ezgi tekrarı', 'Melody echo'),
    ExamFocus.transitions => tr('Zor geçişler', 'Hard steps'),
    ExamFocus.rhythm => tr('Ritim tekrarı', 'Rhythm echo'),
    ExamFocus.singleTone => tr('Tek ses', 'Single note'),
    ExamFocus.ear => tr('Kulak', 'Ear'),
    ExamFocus.piece => tr('Eser seslendirme', 'Prepared piece'),
    ExamFocus.mock => tr('Deneme sınavı', 'Mock exam'),
  };

  String get detail => switch (this) {
    ExamFocus.melody => tr(
      'Kısa ezgileri dinleyip aynı sırayla söyle.',
      'Hear short melodies and sing them back in order.',
    ),
    ExamFocus.transitions => tr(
      'Bir ezgide seni zorlayan iki notayı ayrıca çalış, sonra bütününe dön.',
      'Practise the two notes of a melody that are hard for you, then the whole.',
    ),
    ExamFocus.rhythm => tr(
      'Duyduğun ritmi alkışla tekrar et.',
      'Clap back the rhythm you hear.',
    ),
    ExamFocus.singleTone => tr(
      'Piyanodan duyduğun sesi söyle.',
      'Sing the note you hear on the piano.',
    ),
    ExamFocus.ear => tr(
      'Dinleme becerilerinden en çok zorlandığın.',
      'The listening skill you find hardest.',
    ),
    ExamFocus.piece => tr(
      'Hazırladığın eseri jüri karşısındaymış gibi söyle.',
      'Sing your prepared piece as if for the jury.',
    ),
    ExamFocus.mock => tr(
      'İstasyonları jüri sırasıyla, yardımsız dene.',
      'Go through the stations in jury order, without aids.',
    ),
  };
}

/// Areas the learner can pick (the mock exam is the last-week rule's).
const examFocusChoices = [
  ExamFocus.melody,
  ExamFocus.transitions,
  ExamFocus.rhythm,
  ExamFocus.singleTone,
  ExamFocus.ear,
  ExamFocus.piece,
];

/// Answers-map keys.
const examDateKey = 'examDate', examFocusKey = 'examFocus';
const examWeekKey = 'examWeek';

/// The exam date the learner set, or null.
DateTime? examDateFrom(Map<String, Object?> answers) {
  final v = answers[examDateKey];
  if (v is! String) return null;
  final d = DateTime.tryParse(v);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

ExamFocus? examFocusFrom(Map<String, Object?> answers) =>
    ExamFocusInfo.fromId(answers[examFocusKey]);

void writeExamPlan(
  Map<String, Object?> answers, {
  DateTime? date,
  ExamFocus? focus,
}) {
  if (date == null) {
    answers.remove(examDateKey);
  } else {
    answers[examDateKey] =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
  if (focus == null) {
    answers.remove(examFocusKey);
  } else {
    answers[examFocusKey] = focus.id;
  }
  // A changed plan picks the week's focus again.
  answers.remove(examWeekKey);
}

/// Whole days from [now]'s day to the exam; null without a date or once
/// the exam day has passed. 0 is the exam day.
int? daysToExam(DateTime? exam, DateTime now) {
  if (exam == null) return null;
  final today = DateTime(now.year, now.month, now.day);
  final days = DateTime(
    exam.year,
    exam.month,
    exam.day,
  ).difference(today).inDays;
  return days < 0 ? null : days;
}

/// Monday of [now]'s week, as a day key.
String weekKeyOf(DateTime now) {
  final monday = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: now.weekday - 1));
  return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-'
      '${monday.day.toString().padLeft(2, '0')}';
}

/// Why this focus was picked, said plainly on Today.
enum ExamFocusReason { examWeek, chosen, weakest, start }

typedef WeeklyExamFocus = ({
  ExamFocus focus,
  ExamFocusReason reason,

  /// The listening trainer for [ExamFocus.ear]; null otherwise.
  TrainerKind? trainer,
});

/// The week's focus, in this order:
/// 1. the exam is within 7 days: the mock exam (practise the real order);
/// 2. the area the learner picked;
/// 3. the weakest listening skill with enough evidence ([ProgressInsight]);
/// 4. no evidence yet: melody echo, the exam's core singing task.
WeeklyExamFocus pickWeeklyExamFocus({
  required ExamFocus? chosen,
  required int? daysLeft,
  required ProgressInsight insight,
  bool mockExamOpen = true,
}) {
  if (daysLeft != null && daysLeft <= 7 && mockExamOpen) {
    return (
      focus: ExamFocus.mock,
      reason: ExamFocusReason.examWeek,
      trainer: null,
    );
  }
  final weakest = insight.weakest?.kind;
  if (chosen != null) {
    return (
      focus: chosen,
      reason: ExamFocusReason.chosen,
      trainer: chosen == ExamFocus.ear ? weakest : null,
    );
  }
  if (weakest != null) {
    return (
      focus: ExamFocus.ear,
      reason: ExamFocusReason.weakest,
      trainer: weakest,
    );
  }
  return (
    focus: ExamFocus.melody,
    reason: ExamFocusReason.start,
    trainer: null,
  );
}

/// The week's focus, kept for the whole week once picked (so it does not
/// flip with every answer). A new week, or a changed plan, picks again; the
/// exam-week rule always wins.
WeeklyExamFocus weeklyExamFocus(
  Map<String, Object?> answers, {
  required DateTime now,
  required ProgressInsight insight,
  bool mockExamOpen = true,
}) {
  final daysLeft = daysToExam(examDateFrom(answers), now);
  final fresh = pickWeeklyExamFocus(
    chosen: examFocusFrom(answers),
    daysLeft: daysLeft,
    insight: insight,
    mockExamOpen: mockExamOpen,
  );
  if (fresh.reason == ExamFocusReason.examWeek) return fresh;
  final week = weekKeyOf(now);
  final kept = answers[examWeekKey];
  if (kept is Map && kept['week'] == week) {
    final focus = ExamFocusInfo.fromId(kept['focus']);
    final reason = ExamFocusReason.values.asNameMap()[kept['reason']];
    final trainer = TrainerKind.values
        .where((k) => k.id == kept['trainer'])
        .firstOrNull;
    if (focus != null && reason != null) {
      return (focus: focus, reason: reason, trainer: trainer);
    }
  }
  answers[examWeekKey] = {
    'week': week,
    'focus': fresh.focus.id,
    'reason': fresh.reason.name,
    if (fresh.trainer != null) 'trainer': fresh.trainer!.id,
  };
  return fresh;
}
