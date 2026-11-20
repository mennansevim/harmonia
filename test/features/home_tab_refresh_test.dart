import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/app/app_services.dart';
import 'package:resonia/application/practice_preferences.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/learning/daily_plan.dart';
import 'package:resonia/domain/models/learner_profile.dart';
import 'package:resonia/features/home/home_screen.dart';
import 'package:resonia/infrastructure/audio/orphan_audio_cleaner.dart';

class _CountingHistory extends InMemoryResultHistory {
  int loads = 0;

  @override
  Future<List<ResultHistoryEntry>> load() {
    loads++;
    return super.load();
  }
}

/// Saves never finish: models a store still writing when the plan closes.
class _StalledSavePreferences extends InMemoryPracticePreferences {
  @override
  Future<void> saveDailyBudget(DailyBudget budget) => Completer<void>().future;
}

class _CountingPreferences extends InMemoryPracticePreferences {
  int budgetReads = 0;

  @override
  Future<DailyBudget?> loadDailyBudget() {
    budgetReads++;
    return super.loadDailyBudget();
  }
}

Widget _app(
  _CountingHistory history,
  ValueNotifier<OrphanCleanupReport?> cleanup, {
  PracticePreferencesRepository? preferences,
}) => AppServices(
  history: history,
  cleanup: cleanup,
  preferences: preferences,
  child: MaterialApp(
    home: HomeScreen(
      profile: LearnerProfile(
        goal: PracticeGoal.foundations,
        createdAt: DateTime.utc(2026, 10, 20),
      ),
      onOpenSettings: () {},
    ),
  ),
);

Finder _ring(int target) => find.bySemanticsLabel(
  'Günlük çalışma rotası: $target dakikanın 0 dakikası',
);

Future<void> _tab(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  late ValueNotifier<OrphanCleanupReport?> cleanup;
  setUp(() => cleanup = ValueNotifier(null));
  tearDown(() => cleanup.dispose());

  testWidgets('selecting a tab re-reads history for that tab only', (
    tester,
  ) async {
    final history = _CountingHistory();
    final preferences = _CountingPreferences();
    await tester.pumpWidget(_app(history, cleanup, preferences: preferences));
    await tester.pumpAndSettle();
    expect(history.loads, 1);
    expect(preferences.budgetReads, 1);

    await _tab(tester, 'tab_practice');
    await _tab(tester, 'tab_profile');
    expect(history.loads, 1, reason: 'static tabs never read history');

    await _tab(tester, 'tab_progress');
    expect(history.loads, 2, reason: 'first Progress visit only');

    await _tab(tester, 'tab_today');
    expect(history.loads, 3, reason: 'Today only; hidden Progress untouched');

    await _tab(tester, 'tab_progress');
    expect(history.loads, 4, reason: 'Progress only; hidden Today untouched');

    await _tab(tester, 'tab_today');
    expect(history.loads, 5);
    expect(
      preferences.budgetReads,
      1,
      reason: 'Today keeps its preference state across tab switches',
    );
    expect(find.byKey(const Key('today_card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved budget reaches the first load without a second read', (
    tester,
  ) async {
    final history = _CountingHistory();
    final preferences = _CountingPreferences();
    await preferences.saveDailyBudget(DailyBudget.five);
    await tester.pumpWidget(_app(history, cleanup, preferences: preferences));
    await tester.pumpAndSettle();
    expect(_ring(5), findsOneWidget);
    expect(history.loads, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('budget chosen in the daily plan shows after closing it', (
    tester,
  ) async {
    final history = _CountingHistory();
    final preferences = _CountingPreferences();
    await tester.pumpWidget(_app(history, cleanup, preferences: preferences));
    await tester.pumpAndSettle();
    expect(_ring(12), findsOneWidget);

    await tester.tap(find.byKey(const Key('open_daily_plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('budget_5')));
    await tester.pumpAndSettle();
    final loadsBeforeClose = history.loads;
    await tester.tap(find.byKey(const Key('lesson_close')));
    await tester.pumpAndSettle();

    expect(_ring(5), findsOneWidget);
    expect(history.loads, loadsBeforeClose + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plan choice shows even while its save is still writing', (
    tester,
  ) async {
    final history = _CountingHistory();
    await tester.pumpWidget(
      _app(history, cleanup, preferences: _StalledSavePreferences()),
    );
    await tester.pumpAndSettle();
    expect(_ring(12), findsOneWidget);
    await tester.tap(find.byKey(const Key('open_daily_plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('budget_15')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lesson_close')));
    await tester.pumpAndSettle();
    expect(_ring(15), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
