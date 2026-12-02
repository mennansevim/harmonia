// DESIGN-30: path level per skill (never drops) and the review-due dot.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/review_memory.dart';
import 'package:resonia/trainer/domain/skill_level.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Future<TrainerStore> _store() async {
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  return store;
}

void main() {
  final lang = Lang.en;
  setUp(() => Lang.en = false);
  tearDown(() => Lang.en = lang);

  test('the level rule', () {
    expect(pathLevel(done: 0, total: 10, finalConfirmed: false), 0);
    expect(pathLevel(done: 1, total: 10, finalConfirmed: false), 1);
    expect(pathLevel(done: 5, total: 10, finalConfirmed: false), 2);
    expect(pathLevel(done: 10, total: 10, finalConfirmed: false), 3);
    expect(pathLevel(done: 10, total: 10, finalConfirmed: true), 4);
    // A confirmed exam alone is not the whole path.
    expect(pathLevel(done: 9, total: 10, finalConfirmed: true), 2);
  });

  test(
    'the store reads finished nodes; a poor retry never lowers it',
    () async {
      final store = await _store();
      final path = trainerPaths[TrainerKind.pitch]!;
      expect(store.pathLevelOf(TrainerKind.pitch), 0);
      store.completeNode(path.nodes.first, 1);
      expect(store.pathLevelOf(TrainerKind.pitch), 1);
      final exam = path.nodes.firstWhere((n) => n.kind == NodeKind.finalExam);
      store.completeNode(exam, 0.9, correct: 18, total: 20);
      expect(store.pathLevelOf(TrainerKind.pitch), 3);
      store.completeNode(path.nodes.first, 0.1);
      expect(store.pathLevelOf(TrainerKind.pitch), 3);
    },
  );

  test('due cards are counted per skill', () async {
    final store = await _store();
    expect(store.dueCountOf(TrainerKind.pitch), 0);
    store.memory['pitch'] = {
      '0': ItemMemory(
        halfLifeDays: 1,
        lastSeen: store.now.subtract(const Duration(days: 3)),
      ),
      '2': ItemMemory(halfLifeDays: 30, lastSeen: store.now),
    };
    expect(store.dueCountOf(TrainerKind.pitch), 1);
    expect(store.dueCountOf(TrainerKind.interval), 0);
  });

  testWidgets('the skill map shows the level and the review dot', (
    tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = await _store();
    store.completeNode(trainerPaths[TrainerKind.pitch]!.nodes.first, 1);
    store.memory['pitch'] = {
      '0': ItemMemory(
        halfLifeDays: 1,
        lastSeen: store.now.subtract(const Duration(days: 3)),
      ),
    };
    await tester.pumpWidget(app(store));
    await settle(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: StatsTab()),
          ),
        );
    await settle(tester, 1000);
    await tester.scrollUntilVisible(
      find.byKey(const Key('path_level_pitch')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final badge = tester.widget<PathLevelBadge>(
      find.byKey(const Key('path_level_pitch')),
    );
    expect(badge.level, 1);
    expect(badge.fading, isTrue);
    expect(find.byKey(const Key('path_level_fading')), findsOneWidget);
    expect(find.textContaining('1 kart tekrar bekliyor'), findsWidgets);
    // The explanation is folded behind a button until asked for.
    expect(find.byKey(const Key('path_level_note')), findsNothing);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('path_level_info')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('path_level_note')), findsOneWidget);
  });
}
