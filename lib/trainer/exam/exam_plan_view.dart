import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/exam_plan.dart';
import '../domain/pro_plan.dart';
import '../domain/trainers.dart';
import '../home/daily_route.dart';
import '../home/home_shell.dart' show focusTrainer;
import '../koro/clap_rhythm.dart';
import '../koro/exercise_catalog.dart';
import '../koro/melody_echo.dart';
import '../domain/phrase_lessons.dart';
import '../learn/phrase_lesson_screen.dart';
import '../learn/skill_screen.dart';
import '../sing/sing_note_station_screen.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'mock_exam_screen.dart';

/// The week's exam focus for [store], or null when the exam is not one of
/// the learner's goals.
WeeklyExamFocus? examFocusFor(TrainerStore store) {
  if (!goalsFrom(store.answers).contains(PracticeGoal.exam)) return null;
  return weeklyExamFocus(
    store.answers,
    now: store.now,
    insight: store.progressInsight,
    mockExamOpen: !store.isFeatureLocked(ProFeature.mockExam),
  );
}

/// Opens the exercise behind a focus. Practice routes only: aids stay on,
/// except in the mock exam, which keeps its own no-aid stations.
void openExamFocus(BuildContext context, WeeklyExamFocus f) {
  final store = TrainerScope.read(context).store;
  switch (f.focus) {
    case ExamFocus.melody:
      pushExercise(context, const MelodyEchoScreen(), deviceOnly: true);
    case ExamFocus.transitions:
      // Sing a phrase, practise its hard step, go back to it: the
      // "rising and falling" lesson is that path.
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PhraseLessonScreen(lesson: phraseLessons.first),
        ),
      );
    case ExamFocus.rhythm:
      pushExercise(context, const ClapRhythmScreen());
    case ExamFocus.singleTone:
      pushExercise(context, const SingNoteStationScreen(), deviceOnly: true);
    case ExamFocus.ear:
      unawaited(openSkill(context, f.trainer ?? focusTrainer(store)));
    case ExamFocus.piece:
      pushExercise(context, const PieceStationScreen());
    case ExamFocus.mock:
      openMockExam(context);
  }
}

String _reason(WeeklyExamFocus f) => switch (f.reason) {
  ExamFocusReason.examWeek => tr(
    'Sınav haftası: istasyonları jüri sırasıyla, yardımsız dene.',
    'Exam week: go through the stations in jury order, without aids.',
  ),
  ExamFocusReason.chosen => tr('Seçtiğin alan.', 'The area you picked.'),
  ExamFocusReason.weakest => tr(
    'Dinleme becerilerinde ilk denemede en çok zorlandığın: ${f.trainer!.shortTitle}.',
    'The listening skill with your lowest first tries: ${f.trainer!.shortTitle}.',
  ),
  ExamFocusReason.start => tr(
    'Henüz yeterli dinleme verisi yok; sınavın temel şarkı göreviyle başla.',
    'Not enough listening data yet; start with the exam’s core singing task.',
  ),
};

/// Today's exam focus card (P5). A suggestion next to the day's route: it
/// does not change the route or when the day counts as done.
class ExamFocusCard extends StatelessWidget {
  const ExamFocusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final f = examFocusFor(store);
    if (f == null) return const SizedBox.shrink();
    final days = daysToExam(examDateFrom(store.answers), store.now);
    // Nothing to base a focus on yet (no date, no area, too little
    // listening data): one quiet line to set the plan instead of a card
    // that says it does not know (usability review 2026-12-06).
    if (f.reason == ExamFocusReason.start &&
        days == null &&
        examFocusFrom(store.answers) == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: AppCard(
          key: const Key('exam_focus_start'),
          radius: 22,
          padding: EdgeInsets.zero,
          child: Semantics(
            button: true,
            label: tr(
              'Sınava hazırlanıyor musun? Tarih ve alan seç.',
              'Preparing for an exam? Pick the date and area.',
            ),
            excludeSemantics: true,
            // A screen reader activates the node itself: excludeSemantics drops
            // the inner tap (dogfood 2026-12-07).
            onTap: () => unawaited(showExamPlanSheet(context)),
            child: InkWell(
              key: const Key('exam_plan_edit'),
              borderRadius: BorderRadius.circular(22),
              onTap: () => unawaited(showExamPlanSheet(context)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                child: Row(
                  children: [
                    Icon(Ic.calendar, size: 20, color: TC.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              'Sınava hazırlanıyor musun?',
                              'Preparing for an exam?',
                            ),
                            style: TT.title.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr(
                              'Tarih ve alan seç; haftanın odağını buna göre kuralım.',
                              'Pick the date and area; the week’s focus follows them.',
                            ),
                            style: TT.small,
                          ),
                        ],
                      ),
                    ),
                    Icon(Ic.chevronRight, size: 18, color: TC.muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    final title = f.focus == ExamFocus.ear && f.trainer != null
        ? '${f.focus.title} · ${f.trainer!.shortTitle}'
        : f.focus.title;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        key: const Key('exam_focus_card'),
        radius: 22,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Tag(
                  tr('BU HAFTANIN ODAĞI', 'THIS WEEK’S FOCUS'),
                  color: TC.warn,
                ),
                if (days != null)
                  Tag(
                    days == 0
                        ? tr('SINAV BUGÜN', 'EXAM TODAY')
                        : tr('SINAVA $days GÜN', '$days DAYS TO THE EXAM'),
                    key: const Key('exam_days_left'),
                    color: TC.primary,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(title, key: const Key('exam_focus_title'), style: TT.title),
            const SizedBox(height: 2),
            Text(f.focus.detail, style: TT.small),
            const SizedBox(height: 4),
            Text(
              _reason(f),
              key: const Key('exam_focus_reason'),
              style: TT.small.copyWith(color: TC.ink),
            ),
            const SizedBox(height: 10),
            SoftButton(
              key: const Key('exam_focus_open'),
              label: tr('Odağı çalış', 'Practise the focus'),
              onPressed: () => openExamFocus(context, f),
            ),
            TextLink(
              days == null && examFocusFrom(store.answers) == null
                  ? tr(
                      'Sınav tarihini ve alanını seç',
                      'Set the exam date and area',
                    )
                  : tr('Sınav planını değiştir', 'Change the exam plan'),
              key: const Key('exam_plan_edit'),
              onTap: () => unawaited(showExamPlanSheet(context)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Optional exam date and study area. Both can be left empty or cleared.
Future<void> showExamPlanSheet(BuildContext context) {
  final store = TrainerScope.read(context).store;
  return showTrainerSheet<void>(
    context,
    (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: StatefulBuilder(
        builder: (context, setState) {
          final date = examDateFrom(store.answers);
          final focus = examFocusFrom(store.answers);
          void save({DateTime? d, ExamFocus? f, bool clearDate = false}) {
            writeExamPlan(
              store.answers,
              date: clearDate ? null : (d ?? date),
              focus: f,
            );
            store.save();
            setState(() {});
          }

          return ListView(
            shrinkWrap: true,
            children: [
              Text(
                tr('Sınav planı', 'Exam plan'),
                textAlign: TextAlign.center,
                style: TT.h3,
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'İkisi de isteğe bağlı. Tarih, sınav haftasında deneme sınavını öne alır; alan, haftanın odağını belirler. Seçmezsen odak dinleme verinden gelir.',
                  'Both are optional. The date brings the mock exam forward in exam week; the area sets the week’s focus. Without one, the focus comes from your listening data.',
                ),
                textAlign: TextAlign.center,
                style: TT.small,
              ),
              const SizedBox(height: 14),
              Text(tr('Sınav tarihi', 'Exam date'), style: TT.section),
              const SizedBox(height: 6),
              SoftButton(
                key: const Key('exam_date_pick'),
                label: date == null
                    ? tr('Tarih seç', 'Pick a date')
                    : tr(
                        '${date.day}.${date.month}.${date.year} · değiştir',
                        '${date.day}.${date.month}.${date.year} · change',
                      ),
                onPressed: () async {
                  final today = DateTime(
                    store.now.year,
                    store.now.month,
                    store.now.day,
                  );
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date != null && !date.isBefore(today)
                        ? date
                        : today.add(const Duration(days: 30)),
                    firstDate: today,
                    lastDate: today.add(const Duration(days: 730)),
                  );
                  if (picked != null) save(d: picked, f: focus);
                },
              ),
              if (date != null)
                TextLink(
                  tr('Tarihi kaldır', 'Remove the date'),
                  key: const Key('exam_date_clear'),
                  onTap: () => save(f: focus, clearDate: true),
                ),
              const SizedBox(height: 12),
              Text(
                tr('Çalışmak istediğin alan', 'Area to work on'),
                style: TT.section,
              ),
              const SizedBox(height: 6),
              for (final f in examFocusChoices)
                ChoiceTile(
                  key: Key('exam_focus_${f.id}'),
                  label: f.title,
                  selected: focus == f,
                  multi: false,
                  onTap: () => save(f: focus == f ? null : f),
                ),
              const SizedBox(height: 8),
              SoftButton(
                key: const Key('exam_plan_done'),
                label: tr('Tamam', 'Done'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// After a finished mock exam: practice shortcuts. Aids are back on here;
/// nothing about the sitting is scored.
class MockExamAfterLinks extends StatelessWidget {
  const MockExamAfterLinks({super.key, this.melody});

  /// The melody sung at the melody station; null when it was skipped.
  final EchoPlacement? melody;

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    final weak = store.progressInsight.weakest?.kind ?? focusTrainer(store);
    return Column(
      key: const Key('exam_after'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('Şimdi çalış', 'Practise now'), style: TT.section),
        const SizedBox(height: 4),
        Text(
          tr(
            'Denemede zorlandığın yeri yardımlarla çalış.',
            'Work on what was hard in the mock exam, with aids on.',
          ),
          style: TT.small,
        ),
        const SizedBox(height: 8),
        // The drill needs a melody the learner has just sung: the
        // station's own. Without one, a practice round comes first.
        SoftButton(
          key: const Key('exam_after_drill'),
          label: melody == null
              ? tr('Ezgi tekrarını çalış', 'Practise melody echo')
              : tr(
                  'Denemedeki ezgide zor geçişi çalış',
                  'Practise a hard step of the exam melody',
                ),
          onPressed: () => pushExercise(
            context,
            melody == null
                ? const MelodyEchoScreen()
                : MelodyEchoScreen(placement: melody, drillFirst: true),
            deviceOnly: true,
          ),
        ),
        const SizedBox(height: 8),
        SoftButton(
          key: const Key('exam_after_rhythm'),
          label: tr('Ritmi çalış', 'Practise rhythm'),
          onPressed: () => pushExercise(context, const ClapRhythmScreen()),
        ),
        const SizedBox(height: 8),
        SoftButton(
          key: const Key('exam_after_ear'),
          label: tr('Kulak: ${weak.shortTitle}', 'Ear: ${weak.shortTitle}'),
          onPressed: () => unawaited(openSkill(context, weak)),
        ),
      ],
    );
  }
}
