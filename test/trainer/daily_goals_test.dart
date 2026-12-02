// DESIGN-28: daily XP goal, quests, streak page and 14/100 streak badges.
// The store clock is 2026-10-29 09:00 (a Thursday).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/badges.dart';
import 'package:resonia/trainer/domain/daily_goals.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/home/daily_goal.dart';
import 'package:resonia/trainer/learn/session_end.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/stats/streak_screen.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Future<TrainerStore> _store() async {
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  return store;
}

void _answer(TrainerStore store, int right, int wrong) {
  for (var i = 0; i < right; i++) {
    store.recordAnswer(TrainerKind.pitch, '0', true);
  }
  for (var i = 0; i < wrong; i++) {
    store.recordAnswer(TrainerKind.pitch, '2', false);
  }
}

/// Marks [daysBack] days before today (1 = yesterday) as practised.
void _pastDays(TrainerStore store, Iterable<int> daysBack) {
  final now = store.now;
  for (final b in daysBack) {
    store.days[dayKey(DateTime(now.year, now.month, now.day - b))] =
        DayActivity(questions: 1, correct: 1);
  }
}

Future<void> _pump(WidgetTester tester, TrainerStore store, Widget page) async {
  final view = tester.view;
  view.physicalSize = const Size(1170, 2532);
  view.devicePixelRatio = 3;
  addTearDown(view.reset);
  await tester.pumpWidget(app(store));
  await settle(tester);
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => page));
  await settle(tester, 1000);
}

void main() {
  final lang = Lang.en;
  setUp(() => Lang.en = false);
  tearDown(() => Lang.en = lang);

  group('goal', () {
    test('the default goal follows the chosen daily minutes', () {
      expect(xpGoalForMinutes(3), 20);
      expect(xpGoalForMinutes(5), 30);
      expect(xpGoalForMinutes(10), 50);
      expect(xpGoalForMinutes(15), 80);
      expect(xpGoalForMinutes(20), 100);
      for (final m in [3, 5, 10, 15, 20]) {
        expect(dailyXpGoalChoices, contains(xpGoalForMinutes(m)));
      }
    });

    test('today\'s XP is exactly what today\'s answers added to xp', () async {
      final store = await _store();
      final before = store.xp;
      _answer(store, 3, 2);
      expect(store.todayXp, store.xp - before);
      expect(store.todayXp, 34);
      expect(store.weeklyXp(), 34);
    });

    test('a picked goal wins, persists and resets', () async {
      final disk = MemoryTrainerPersistence({
        'onboardingDone': true,
        'setupDone': true,
      });
      final store = TrainerStore(disk);
      await store.load();
      expect(store.dailyXpGoal, 50);
      store
        ..dailyXpGoalOverride = 80
        ..save();
      await store.flush();
      expect(store.dailyXpGoal, 80);
      final copy = TrainerStore(disk);
      await copy.load();
      expect(copy.dailyXpGoal, 80);
      await copy.resetAll();
      expect(copy.dailyXpGoal, 50);
    });
  });

  group('quests', () {
    test('a fixed set of three that grants nothing', () async {
      final store = await _store();
      expect(store.todayQuests.map((q) => q.id), ['goal', 'round', 'correct']);
      expect(store.todayQuests.every((q) => !q.done), isTrue);
      final xp = store.xp;
      _answer(store, 10, 0);
      store.recordSession();
      expect(store.todayQuests.every((q) => q.done), isTrue);
      // The quests themselves added no XP beyond the answers.
      expect(store.xp - xp, 100);
    });

    test('an unmeasured session moves only the round quest', () async {
      final store = await _store();
      store.recordSession();
      final by = {for (final q in store.todayQuests) q.id: q};
      expect(by['round']!.done, isTrue);
      expect(by['goal']!.progress, 0);
      expect(by['correct']!.progress, 0);
    });
  });

  group('badges', () {
    test('14 and 100 day badges read the best streak', () {
      final by = {
        for (final s in practiceBadges(
          const BadgeEvidence(
            bestStreak: 15,
            activeDays: 15,
            finishedLessons: 0,
            rangeMeasured: false,
            echoLevel: 0,
            clapLevel: 0,
          ),
        ))
          s.badge: s,
      };
      expect(by[PracticeBadge.streak14]!.earned, isTrue);
      expect(by[PracticeBadge.streak100]!.progress, 15);
      expect(streakMilestones, [3, 7, 14, 30, 100]);
    });

    test('the store\'s best streak is the longest run', () async {
      final store = await _store();
      _pastDays(store, [1, 2, 3, 10, 11]);
      expect(store.bestStreak, 3);
      expect(store.streak, 3);
    });
  });

  testWidgets('the goal card shows XP, quests and the streak link', (
    tester,
  ) async {
    final store = await _store();
    _answer(store, 2, 1);
    await _pump(
      tester,
      store,
      Scaffold(
        body: ListView(children: [DailyGoalCard(store: store)]),
      ),
    );
    expect(find.text('Hedefe 28 XP kaldı'), findsOneWidget);
    expect(find.byKey(const Key('quest_goal')), findsOneWidget);
    expect(find.byKey(const Key('quest_round')), findsOneWidget);
    expect(find.byKey(const Key('quest_correct')), findsOneWidget);
    expect(find.text('0 / 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('daily_goal_streak')));
    await settle(tester, 1000);
    expect(find.byType(StreakScreen), findsOneWidget);
  });

  testWidgets('the goal card says when the goal is done', (tester) async {
    final store = await _store();
    _answer(store, 5, 0);
    await _pump(
      tester,
      store,
      Scaffold(
        body: ListView(children: [DailyGoalCard(store: store)]),
      ),
    );
    expect(find.text('Bugünkü hedef tamam'), findsOneWidget);
  });

  testWidgets('the streak page shows the run, the best and the next badge', (
    tester,
  ) async {
    final store = await _store();
    _pastDays(store, [1, 2, 3, 4, 20, 21, 22, 23, 24, 25]);
    _answer(store, 1, 0);
    await _pump(tester, store, const StreakScreen());
    expect(
      tester.widget<Text>(find.byKey(const Key('streak_count'))).data,
      '5',
    );
    expect(find.text('En uzun: 6 gün'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('streak_next')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('7 günlük seriye 2 gün kaldı'), findsOneWidget);
    expect(find.byKey(const Key('streak_milestone_3')), findsOneWidget);
    expect(find.byKey(const Key('streak_month')), findsOneWidget);
    // DESIGN-45: the last four weeks as dots; 11 of the 28 days practised.
    expect(find.byKey(const Key('streak_matrix')), findsOneWidget);
    expect(find.byKey(const Key('streak_matrix_27')), findsOneWidget);
    expect(find.text('Son 28 gün · 11 gün'), findsOneWidget);
  });

  test('matrix shades by the share of the daily XP goal', () {
    expect(StreakMatrix.level(0, 50), 0);
    expect(StreakMatrix.level(10, 50), 1);
    expect(StreakMatrix.level(30, 50), 2);
    expect(StreakMatrix.level(50, 50), 3);
    expect(StreakMatrix.level(80, 50), 3);
    expect(StreakMatrix.level(5, 0), 3);
  });

  QuizSummary roundOf(int right) {
    final qs = QuizGenerator(
      const QuizConfig(trainer: TrainerKind.pitch, pool: ['0', '7'], length: 5),
    ).session();
    return QuizSummary([
      for (var i = 0; i < qs.length; i++) AnswerRecord(qs[i], i < right),
    ]);
  }

  testWidgets('session end says the round that reached the goal', (
    tester,
  ) async {
    final store = await _store();
    _answer(store, 5, 0);
    await _pump(
      tester,
      store,
      SessionEnd(summary: roundOf(5), title: 'Notalar', onDone: () {}),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('session_goal_title')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Günlük hedef tamam!'), findsOneWidget);
  });

  testWidgets('a later round does not celebrate the goal again', (
    tester,
  ) async {
    final store = await _store();
    _answer(store, 10, 0);
    await _pump(
      tester,
      store,
      SessionEnd(summary: roundOf(5), title: 'Notalar', onDone: () {}),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('session_goal_title')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Günlük hedef zaten tamam'), findsOneWidget);
  });

  group('quiet day', () {
    // The clock is Thursday 2026-10-29.
    test('it bridges the run but adds nothing to it', () async {
      final store = await _store();
      _pastDays(store, [2, 3]);
      store.quietDays.add(dayKey(DateTime(2026, 10, 28)));
      expect(store.streak, 2);
      _answer(store, 1, 0);
      expect(store.streak, 3);
      expect(store.bestStreak, 3);
      expect(store.activeDayCount, 3);
    });

    test('today only, once a week, only with a run to keep', () async {
      final store = await _store();
      expect(store.canTakeQuietDay, isFalse); // no run yet
      _pastDays(store, [1, 2]);
      expect(store.canTakeQuietDay, isTrue);
      store.takeQuietDay();
      expect(store.quietToday, isTrue);
      expect(store.streak, 2);
      store.undoQuietDay();
      expect(store.quietToday, isFalse);
      // Monday of this week already used.
      store.quietDays.add(dayKey(DateTime(2026, 10, 26)));
      expect(store.canTakeQuietDay, isFalse);
      store.takeQuietDay();
      expect(store.quietToday, isFalse);
    });

    test('practising today rules it out and blocks undo', () async {
      final store = await _store();
      _pastDays(store, [1]);
      store.takeQuietDay();
      _answer(store, 1, 0);
      store.undoQuietDay();
      expect(store.quietToday, isTrue); // the practice day wins anyway
      expect(store.streak, 2);
      final fresh = await _store();
      _pastDays(fresh, [1]);
      _answer(fresh, 1, 0);
      expect(fresh.canTakeQuietDay, isFalse);
    });

    test('a quiet-only run is no streak; badges count active days', () {
      expect(bestStreakOf(const [], bridges: [DateTime(2026, 10, 1)]), 0);
      expect(
        bestStreakOf(
          [DateTime(2026, 10, 1), DateTime(2026, 10, 3)],
          bridges: [DateTime(2026, 10, 2)],
        ),
        2,
      );
      expect(bestStreakOf([DateTime(2026, 10, 1), DateTime(2026, 10, 3)]), 1);
    });

    test('quiet days persist and reset', () async {
      final disk = MemoryTrainerPersistence({
        'onboardingDone': true,
        'setupDone': true,
      });
      final store = TrainerStore(disk, clock: () => DateTime(2026, 10, 29, 9));
      await store.load();
      store.quietDays.add('2026-10-27');
      store.save();
      await store.flush();
      final copy = TrainerStore(disk, clock: () => DateTime(2026, 10, 29, 9));
      await copy.load();
      expect(copy.quietDays, {'2026-10-27'});
      await copy.resetAll();
      expect(copy.quietDays, isEmpty);
    });
  });

  testWidgets('the streak page offers and marks the quiet day', (tester) async {
    final store = await _store();
    _pastDays(store, [1, 2]);
    await _pump(tester, store, const StreakScreen());
    await tester.scrollUntilVisible(
      find.byKey(const Key('quiet_take')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(store.canTakeQuietDay, isTrue);
    await tester.ensureVisible(find.byKey(const Key('quiet_take')));
    await settle(tester, 300);
    await tester.tap(find.byKey(const Key('quiet_take')));
    await settle(tester);
    expect(store.quietToday, isTrue);
    expect(find.byKey(const Key('quiet_undo')), findsOneWidget);
    expect(find.byKey(const Key('streak_quiet_29')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bugün sessiz gün: serin korunuyor.'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bugün sessiz gün: serin korunuyor.'), findsOneWidget);
  });
}
