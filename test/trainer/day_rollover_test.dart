// AUDIT-03: the Today tab reads the clock (streak, today's steps, due
// cards). Left in the background overnight, nothing told it the day had
// changed, so it kept showing yesterday until the next save.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, settle, tapKey;

/// The platform's order of states on the way out and back.
void background(WidgetTester tester) {
  for (final s in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void foreground(WidgetTester tester) {
  for (final s in const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

Finder streakChip(String days) => find.descendant(
  of: find.byKey(const Key('streak_badge')),
  matching: find.text(days),
);

Future<void> revealRoutine(WidgetTester tester) async {
  if (find.byKey(const Key('today_details')).evaluate().isNotEmpty) {
    await tapKey(tester, 'today_details');
  }
  await tester.scrollUntilVisible(
    find.byKey(const Key('streak_badge')),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
  });

  testWidgets('coming back on a later day rebuilds the Today tab', (
    tester,
  ) async {
    var now = DateTime(2026, 11, 10, 20);
    final store = TrainerStore(
      MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
      clock: () => now,
    );
    await store.load();
    store.recordAnswer(TrainerKind.pitch, '0', true);
    await tester.pumpWidget(app(store));
    await settle(tester);

    var notified = 0;
    store.addListener(() => notified++);

    // Same day: nothing to refresh.
    background(tester);
    foreground(tester);
    await settle(tester);
    expect(notified, 0);
    expect(store.streak, 1);
    await revealRoutine(tester);
    expect(streakChip('1'), findsOneWidget);

    // Two days later the run is over; the chip must say so on return.
    background(tester);
    now = DateTime(2026, 11, 12, 8);
    foreground(tester);
    await settle(tester);
    expect(notified, 1);
    expect(store.streak, 0);
    await revealRoutine(tester);
    expect(streakChip('0'), findsOneWidget);
  });

  testWidgets('STRAT-04 D2: a learner who never practised sees no zero chips', (
    tester,
  ) async {
    final store = TrainerStore(
      MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
      clock: () => DateTime(2026, 11, 10, 20),
    );
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    expect(find.byKey(const Key('streak_badge')), findsNothing);
    expect(find.byKey(const Key('week_chip')), findsNothing);

    store.recordAnswer(TrainerKind.pitch, '0', true);
    await settle(tester);
    await revealRoutine(tester);
    expect(streakChip('1'), findsOneWidget);
    expect(find.byKey(const Key('week_chip')), findsOneWidget);
  });
}
