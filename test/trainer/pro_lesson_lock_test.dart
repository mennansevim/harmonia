// ADR-042: Premium is the continuation of the lessons. The first stage of
// every skill is free; the shipped gate is off, so nothing is locked today.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/lesson_flow.dart';
import 'package:resonia/trainer/learn/skill_screen.dart';
import 'package:resonia/trainer/settings/membership_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

void main() {
  TrainerStore make() => TrainerStore(MemoryTrainerPersistence());

  group('free boundary', () {
    test('every skill has a free first stage and a paid side', () {
      for (final kind in TrainerKind.values) {
        final nodes = trainerPaths[kind]!.nodes;
        final cp = nodes.indexWhere((n) => n.kind == NodeKind.checkpoint);
        expect(cp, greaterThan(0), reason: '$kind has no checkpoint');
        for (var i = 0; i < nodes.length; i++) {
          expect(
            ProPlan.isProLesson(nodes[i]),
            i > cp,
            reason: '${nodes[i].id} at $i, first checkpoint at $cp',
          );
        }
        expect(nodes.where(ProPlan.isProLesson), isNotEmpty);
        expect(ProPlan.isProLesson(nodes.last), isTrue);
      }
    });

    test('the stage counts checkpoints before the lesson', () {
      final nodes = trainerPaths[TrainerKind.interval]!.nodes;
      final cp = nodes.indexWhere((n) => n.kind == NodeKind.checkpoint);
      expect(ProPlan.lessonStage(nodes.first), 0);
      expect(ProPlan.lessonStage(nodes[cp]), 0);
      expect(ProPlan.lessonStage(nodes[cp + 1]), 1);
      expect(ProPlan.freeLessonStages, 1);
    });
  });

  group('store', () {
    final nodes = trainerPaths[TrainerKind.interval]!.nodes;
    final paid = nodes.firstWhere(ProPlan.isProLesson);
    final laterGate = nodes.lastWhere((n) => n.kind == NodeKind.checkpoint);

    test('nothing is locked while the shipped gate is off', () {
      final s = make();
      expect(ProPlan.gateEnabled, isFalse);
      expect(s.proGate, isFalse);
      for (final kind in TrainerKind.values) {
        for (final n in trainerPaths[kind]!.nodes) {
          expect(s.isProLocked(n), isFalse, reason: n.id);
        }
      }
    });

    test('with the gate on, paid lessons lock and free ones do not', () {
      final s = make()..proGate = true;
      expect(s.hasPro, isFalse);
      for (final n in nodes) {
        expect(s.isProLocked(n), ProPlan.isProLesson(n), reason: n.id);
      }
    });

    test('later checkpoints and the final lock too, unlike isUnlocked', () {
      final s = make()..proGate = true;
      expect(ProPlan.isProLesson(laterGate), isTrue);
      expect(s.isUnlocked(laterGate), isTrue);
      expect(s.isProLocked(laterGate), isTrue);
      expect(s.isProLocked(nodes.last), isTrue);
    });

    test('a lesson already completed stays open', () {
      final s = make()..proGate = true;
      expect(s.completeNode(paid, 1), isTrue);
      expect(s.isProLocked(paid), isFalse);
    });

    test('the gate is not written to the saved document', () async {
      final p = MemoryTrainerPersistence();
      final s = TrainerStore(p)..proGate = true;
      s.completeNode(nodes[1], 1);
      await Future<void>.delayed(Duration.zero);
      final again = TrainerStore(p);
      await again.load();
      expect(again.proGate, isFalse);
    });
  });

  group('screens', () {
    final nodes = trainerPaths[TrainerKind.interval]!.nodes;
    final paid = nodes.firstWhere(ProPlan.isProLesson);

    Future<TrainerStore> open(
      WidgetTester tester,
      Widget page, {
      required bool gate,
    }) async {
      final store = memoryStore({'onboardingDone': true, 'setupDone': true});
      await store.load();
      store.proGate = gate;
      await tester.pumpWidget(app(store));
      await settle(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacement(MaterialPageRoute<void>(builder: (_) => page));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return store;
    }

    testWidgets('a paid lesson opens the lock page, then membership', (
      tester,
    ) async {
      await open(tester, LessonFlow(node: paid), gate: true);
      expect(find.byKey(const Key('pro_lock')), findsOneWidget);
      expect(find.text(paid.title), findsOneWidget);
      await tester.tap(find.byKey(const Key('pro_lock_membership')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(MembershipScreen), findsOneWidget);
    });

    testWidgets('a free lesson is not replaced by the lock page', (
      tester,
    ) async {
      await open(tester, LessonFlow(node: nodes[1]), gate: true);
      expect(find.byKey(const Key('pro_lock')), findsNothing);
    });

    testWidgets('the same paid lesson opens normally with the gate off', (
      tester,
    ) async {
      await open(tester, LessonFlow(node: paid), gate: false);
      expect(find.byKey(const Key('pro_lock')), findsNothing);
    });

    testWidgets('the lesson list marks paid lessons only when gated', (
      tester,
    ) async {
      await open(
        tester,
        const SkillScreen(trainer: TrainerKind.interval),
        gate: false,
      );
      await tester.scrollUntilVisible(
        find.text(paid.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Premium ile açılır'), findsNothing);
    });

    testWidgets('after the free stage, tapping a later paid lesson in the '
        'list opens the lock page', (tester) async {
      final store = await open(
        tester,
        const SkillScreen(trainer: TrainerKind.interval),
        gate: true,
      );
      final later = nodes[nodes.indexOf(paid) + 1];
      expect(store.isUnlocked(later), isFalse);
      await tester.scrollUntilVisible(
        find.text(later.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // Bring the row clear of the pinned header before tapping it.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 200));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(later.title));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('pro_lock')), findsOneWidget);
    });

    testWidgets('STRAT-04: the lock page previews the stage it opens', (
      tester,
    ) async {
      await open(tester, LessonFlow(node: paid), gate: true);
      expect(find.text('Yolun devam ediyor'), findsOneWidget);
      expect(find.text('BASAMAK 2 · PREMIUM'), findsOneWidget);
      // The stage's new intervals, by name, before the action.
      final adds = find.byKey(const Key('pro_lock_adds'));
      expect(adds, findsOneWidget);
      for (final id in paid.newItems) {
        expect(
          find.descendant(
            of: adds,
            matching: find.text(
              itemLabel(TrainerKind.interval, id, long: true),
            ),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('STRAT-04: no Premium stage tag while the gate is off', (
      tester,
    ) async {
      await open(
        tester,
        const SkillScreen(trainer: TrainerKind.interval),
        gate: false,
      );
      await tester.scrollUntilVisible(
        find.text('BASAMAK 2'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('stage_premium_BASAMAK 2')), findsNothing);
    });

    testWidgets('STRAT-04: with the gate on, paid stages carry the tag', (
      tester,
    ) async {
      await open(
        tester,
        const SkillScreen(trainer: TrainerKind.interval),
        gate: true,
      );
      expect(find.byKey(const Key('stage_premium_BASAMAK 1')), findsNothing);
      await tester.scrollUntilVisible(
        find.text('BASAMAK 2'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('stage_premium_BASAMAK 2')), findsOneWidget);
    });

    testWidgets('the lesson list shows the Premium mark with the gate on', (
      tester,
    ) async {
      await open(
        tester,
        const SkillScreen(trainer: TrainerKind.interval),
        gate: true,
      );
      await tester.scrollUntilVisible(
        find.text(paid.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Premium ile açılır'), findsWidgets);
    });
  });
}
