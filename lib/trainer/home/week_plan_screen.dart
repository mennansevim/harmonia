import 'package:flutter/material.dart';

import '../../domain/lang.dart';
import '../app/scope.dart';
import '../domain/trainers.dart';
import '../state/trainer_store.dart';
import '../ui/kit.dart';
import 'daily_route.dart';
import 'home_shell.dart' show todaySteps;
import 'today_steps.dart' show nextRequiredStep;

/// F2: the next 7 days as the route plans them today. A draft projection:
/// finishing lessons, picking a session length or changing goals moves it.
class WeekPlanScreen extends StatelessWidget {
  const WeekPlanScreen({super.key});

  static String weekday(DateTime d) => switch (d.weekday) {
    1 => tr('Pazartesi', 'Monday'),
    2 => tr('Salı', 'Tuesday'),
    3 => tr('Çarşamba', 'Wednesday'),
    4 => tr('Perşembe', 'Thursday'),
    5 => tr('Cuma', 'Friday'),
    6 => tr('Cumartesi', 'Saturday'),
    _ => tr('Pazar', 'Sunday'),
  };

  /// The seven days for [store], read the same way by every plan view.
  static List<PlanDay> daysOf(TrainerStore store) => weekPlan(
    store.answers,
    store.dailyMinutes,
    today: store.now,
    hasLesson: (k) => store.nextNode(k) != null,
  );

  /// The lesson of day [i] (1 = tomorrow) for a learner in the programme;
  /// null without one. Only tomorrow can be named, and only once today's
  /// round is done: what opens later depends on the rounds in between.
  static String? programmeLesson(TrainerStore store, int i) {
    if (store.activePackage == null) return null;
    final step = i == 1 && store.packageDoneToday
        ? store.tomorrowCursor?.step
        : null;
    return step?.title ?? tr('Programdaki sıradaki ders', 'Next lesson');
  }

  /// [lesson] names the day's lesson in place of the goal's own path (the
  /// programme decides it, not the track).
  static List<String> stepNames(PlanDay day, {String? lesson}) => [
    if (day.route.breath)
      tr(
        'Nefes ${day.route.breathSeconds ~/ 60} dk',
        'Breath ${day.route.breathSeconds ~/ 60} min',
      ),
    if (day.route.warmUpStep)
      tr('Isınma (isteğe bağlı, taslak)', 'Warm-up (optional, draft)'),
    if (day.route.lesson)
      lesson ??
          (day.lesson == null
              ? tr('Serbest çalışma', 'Free practice')
              : tr(
                  '${day.lesson!.shortTitle} dersi',
                  '${day.lesson!.shortTitle} lesson',
                )),
    if (day.route.echoStep != null) tr('Yankı alıştırması', 'Echo practice'),
    if (day.route.optionalSingStep)
      tr(
        'Söyle (isteğe bağlı, aralık varsa)',
        'Sing (optional, with a known range)',
      ),
    if (day.route.voiceStep) tr('Ses adımı', 'Voice step'),
    if (day.route.weakStep)
      tr('Zayıf beceri (veri varsa)', 'Weak skill (with data)'),
  ];

  @override
  Widget build(BuildContext context) {
    final store = TrainerScope.of(context).store;
    return Scaffold(
      appBar: AppBar(title: Text(tr('7 günlük plan', '7-day plan'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            tr(
              'Hedeflerine ve günlük ${store.dailyMinutes} dakikana göre '
                  'taslak plan. Ders bitirdikçe ve seans seçtikçe değişir; '
                  'tekrar kartları zamanı gelince eklenir.',
              'A draft plan from your goals and ${store.dailyMinutes} daily '
                  'minutes. It changes as you finish lessons and pick '
                  'sessions; review cards join when due.',
            ),
            style: TT.small,
          ),
          const SizedBox(height: 16),
          const WeekPlanList(),
        ],
      ),
    );
  }
}

/// The 7 days of [weekPlan] as one grouped list: today with the home card's
/// live steps (ticked when done), the other days as drafted. Shared by
/// [WeekPlanScreen] and the Today tab "Bu hafta" (DESIGN-44).
class WeekPlanList extends StatelessWidget {
  const WeekPlanList({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = TrainerScope.of(context);
    final store = scope.store;
    // Today is the only day with progress: its row lists the same steps as
    // the home card, each ticked once done there.
    final today = todaySteps(store, liveAudio: scope.liveAudio);
    final todayDone = [for (final s in today) s.isDone()];
    final todayComplete =
        today.isNotEmpty && nextRequiredStep(today, todayDone) < 0;
    final days = WeekPlanScreen.daysOf(store);
    final programme = store.activePackage != null;
    return RowGroup(
      children: [
        for (final (i, d) in days.indexed)
          KeyedSubtree(
            key: Key('week_day_$i'),
            child: GroupRow(
              title: i == 0
                  ? tr(
                      'Bugün · ${WeekPlanScreen.weekday(d.date)}',
                      'Today · ${WeekPlanScreen.weekday(d.date)}',
                    )
                  : WeekPlanScreen.weekday(d.date),
              subtitle: [
                if (d.goal != null) d.goal!.title,
                if (i == 0 && today.isNotEmpty)
                  [
                    for (final (j, step) in today.indexed)
                      todayDone[j] ? '✓ ${step.short}' : step.short,
                  ].join(' · ')
                else
                  WeekPlanScreen.stepNames(
                    d,
                    lesson: WeekPlanScreen.programmeLesson(store, i),
                  ).join(' · '),
              ].join('\n'),
              subtitleMaxLines: null,
              leading: TintIcon(
                !d.route.lesson
                    ? Ic.lungs
                    : programme
                    ? Ic.notes
                    : d.lesson == null
                    ? Ic.lungs
                    : trainerIcon(d.lesson!),
                tint: i % TC.tints.length,
              ),
              trailing: i == 0 && todayComplete
                  ? Semantics(
                      label: tr('Tamamlandı', 'Completed'),
                      child: Icon(
                        Ic.circleCheck,
                        key: const Key('week_day_done'),
                        color: TC.green,
                      ),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}
