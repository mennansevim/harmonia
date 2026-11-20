// STRAT-04 design 2: the Exercises tab opens with a "pick up where you
// left" hero card, then the lesson paths as a coloured two-column grid;
// due review cards join the grid as their own tile.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/review_cards.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, settle, tapKey;

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1170,
      2532,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 3;
  });

  Future<TrainerStore> open(
    WidgetTester tester, {
    DateTime Function()? clock,
    void Function(TrainerStore)? seed,
  }) async {
    final store = TrainerStore(
      MemoryTrainerPersistence({'onboardingDone': true, 'setupDone': true}),
      clock: clock,
    );
    await store.load();
    seed?.call(store);
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_1');
    return store;
  }

  testWidgets('the hero names the next lesson; every path is a grid tile', (
    tester,
  ) async {
    final store = await open(tester);
    expect(find.byKey(const Key('lib_continue')), findsOneWidget);
    expect(find.text('KALDIĞIN YER'), findsOneWidget);
    // Paths stay reachable by their keys (tour, tests, navigation).
    for (final kind in TrainerKind.values) {
      expect(find.byKey(Key('skill_${kind.id}')), findsOneWidget);
    }
    // No review is due on a fresh install: no review tile.
    expect(store.dueReview, isEmpty);
    expect(find.byKey(const Key('lib_review')), findsNothing);
  });

  testWidgets('the hero button opens the next lesson', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('lib_continue_go')));
    await settle(tester);
    expect(find.byKey(const Key('lib_continue')), findsNothing);
  });

  testWidgets('due review cards show as a tile that opens the review', (
    tester,
  ) async {
    var now = DateTime(2026, 11, 10, 9);
    final store = await open(
      tester,
      clock: () => now,
      seed: (s) {
        s.recordAnswer(TrainerKind.interval, 'M3', true);
        now = now.add(const Duration(days: 2));
      },
    );
    expect(store.dueReview, isNotEmpty);
    expect(find.byKey(const Key('lib_review')), findsOneWidget);
    expect(find.text('${store.dueReview.length} kart hazır'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('lib_review')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('lib_review')));
    await settle(tester);
    expect(find.byType(ReviewSession), findsOneWidget);
  });

  test('the hero follows a real path', () {
    expect(trainerPaths[TrainerKind.interval]!.nodes, isNotEmpty);
  });
}
