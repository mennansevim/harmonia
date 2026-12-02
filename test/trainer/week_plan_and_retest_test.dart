// F2 7-day plan and F4 weekly range re-test card.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/home/daily_route.dart';
import 'package:resonia/trainer/home/week_plan_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

Map<String, Object?> _home({Map<String, Object?> extra = const {}}) => {
  'onboardingDone': true,
  'setupDone': true,
  'dailyMinutes': 10,
  ...extra,
};

void main() {
  test('7 days, goals share the days, lessons from each goal track', () {
    final answers = <String, Object?>{};
    final today = DateTime(2026, 10, 29);
    writeGoals(answers, [
      PracticeGoal.ear,
      PracticeGoal.voice,
    ], day: '2026-10-29');
    final plan = weekPlan(
      answers,
      10,
      today: today,
      hasLesson: (k) => k != TrainerKind.interval,
    );
    expect(plan, hasLength(7));
    expect(plan.first.date, today);
    expect(plan.last.date, DateTime(2026, 11, 4));
    // Two goals: A B A, repeating.
    expect(plan.map((d) => d.goal).take(3), [
      PracticeGoal.ear,
      PracticeGoal.voice,
      PracticeGoal.ear,
    ]);
    // The finished interval path is skipped on the ear track.
    expect(plan.first.lesson, TrainerKind.chord);
    expect(plan[1].lesson, TrainerKind.pitch);
    expect(plan[1].route.voiceStep, isTrue);
  });

  test('a stage day has no lesson and says so', () {
    final answers = <String, Object?>{};
    writeGoals(answers, [PracticeGoal.stage], day: '2026-10-29');
    final plan = weekPlan(
      answers,
      10,
      today: DateTime(2026, 10, 29),
      hasLesson: (_) => true,
    );
    expect(plan.every((d) => d.lesson == null && !d.route.lesson), isTrue);
    expect(WeekPlanScreen.stepNames(plan.first), contains('Nefes 2 dk'));
  });

  testWidgets('the plan page links to the 7-day plan', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    // ENVATO-ADAPT-01: one way into the plan, the calendar button.
    expect(find.byKey(const Key('week_plan_link')), findsNothing);
    await tapKey(tester, 'today_details');
    await tester.scrollUntilVisible(
      find.byKey(const Key('week_plan_link')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapKey(tester, 'week_plan_link');
    expect(find.byType(WeekPlanScreen), findsOneWidget);
    expect(find.byKey(const Key('week_day_6')), findsOneWidget);
    expect(find.textContaining('Bugün · '), findsOneWidget);
  });

  testWidgets('Today splits the plan into today, tomorrow and this week '
      '(DESIGN-44)', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore(_home());
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byKey(const Key('plan_tabs')), findsNothing);
    await tapKey(tester, 'today_details');
    expect(find.byKey(const Key('plan_tabs')), findsOneWidget);
    expect(find.byKey(const Key('today_begin')), findsOneWidget);
    await tester.tap(find.textContaining('Yarın · '));
    await settle(tester);
    expect(find.byKey(const Key('plan_tomorrow')), findsOneWidget);
    expect(find.byKey(const Key('today_begin')), findsNothing);
    expect(find.textContaining('Taslak plan'), findsOneWidget);
    await tester.tap(find.text('Bu hafta'));
    await settle(tester);
    expect(find.byKey(const Key('plan_week')), findsOneWidget);
    expect(find.byKey(const Key('week_day_6')), findsOneWidget);
    await tester.tap(find.textContaining('Bugün · ').first);
    await settle(tester);
    expect(find.byKey(const Key('today_begin')), findsOneWidget);
  });

  test('range re-test is due a week after the last test', () async {
    final store = memoryStore(_home(extra: {'lastRangeDay': '2026-10-23'}));
    await store.load();
    expect(store.daysSinceRangeTest, 6);
    expect(store.rangeRetestDue, isFalse);

    final week = memoryStore(_home(extra: {'lastRangeDay': '2026-10-22'}));
    await week.load();
    expect(week.rangeRetestDue, isTrue);

    final never = memoryStore(_home());
    await never.load();
    expect(never.daysSinceRangeTest, isNull);
    expect(never.rangeRetestDue, isFalse);
    never.addRangeScore(50);
    expect(never.lastRangeDay, '2026-10-29');
  });

  testWidgets('the re-test card shows only when due', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final TrainerStore store = memoryStore(
      _home(extra: {'lastRangeDay': '2026-10-20', 'koroRange': '48-60'}),
    );
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('range_retest')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sesin değişti mi?'), findsOneWidget);
    expect(find.textContaining('9 gün geçti'), findsOneWidget);
  });
}
