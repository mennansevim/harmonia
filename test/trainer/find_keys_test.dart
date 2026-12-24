// DESIGN-31: explicit reference listening, then independent sound cards.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';
import 'package:resonia/trainer/ui/note_scene.dart';
import 'package:resonia/trainer/app/scope.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Future<QuizQuestion> _open(
  WidgetTester tester, {
  required bool lesson,
  Size size = const Size(1170, 2532),
  double ratio = 3,
  bool reveal = true,
  int questions = 1,
}) async {
  final view = tester.view;
  view.physicalSize = size;
  view.devicePixelRatio = ratio;
  addTearDown(view.reset);
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  await tester.pumpWidget(app(store));
  await settle(tester);
  final gen = QuizGenerator(
    const QuizConfig(trainer: TrainerKind.pitch, pool: ['0', '2', '4']),
    random: math.Random(5),
  );
  final q = gen.find(target: '0', choices: 3);
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<void>(
          builder: (_) => QuizView(
            title: 't',
            questions: List.filled(questions, q),
            forceHints: lesson,
            onFinished: (_) {},
          ),
        ),
      );
  await settle(tester);
  if (lesson && reveal) {
    await tester.tap(find.byKey(const Key('quiz_find_reference')));
    await settle(tester, 700);
  }
  return q;
}

void main() {
  final lang = Lang.en;
  tearDown(() => Lang.en = lang);

  testWidgets('first listen is explicit and answer controls appear after it', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: true, reveal: false);
    expect(find.bySemanticsLabel('Dinle'), findsOneWidget);
    expect(find.bySemanticsLabel('Ses A'), findsNothing);
    expect(find.byKey(const Key('quiz_find_submit')), findsNothing);
    final context = tester.element(find.byType(QuizView));
    final scope = TrainerScope.of(context);
    expect(scope.audio.playing.value, isFalse);
    final before = tester.getCenter(
      find.byKey(const Key('quiz_find_reference')),
    );
    await tester.tap(find.bySemanticsLabel('Dinle'));
    await settle(tester, 700);
    // The one main button keeps its place while the answers come in.
    expect(
      tester.getCenter(find.byKey(const Key('quiz_find_reference'))),
      before,
    );
    expect(find.bySemanticsLabel('Ses A'), findsOneWidget);
    expect(find.byKey(const Key('quiz_find_submit')), findsNothing);
    expect(scope.store.totalQuestions, 0);
  });

  testWidgets('each new question starts with listening again', (tester) async {
    Lang.en = false;
    final q = await _open(tester, lesson: true, questions: 2);
    await tester.tap(
      find.bySemanticsLabel('Ses ${String.fromCharCode(65 + q.correctIndex)}'),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('quiz_find_submit')));
    await tester.tap(find.byKey(const Key('quiz_find_submit')));
    await settle(tester, 1500);
    expect(find.text('2/2'), findsOneWidget);
    expect(find.bySemanticsLabel('Dinle'), findsOneWidget);
    // Neither to a finger nor to a screen reader.
    expect(find.semantics.byLabel('Ses A'), findsNothing);
    expect(find.byKey(const Key('quiz_sound_0')).hitTestable(), findsNothing);
    expect(find.byKey(const Key('quiz_find_submit')), findsNothing);
  });

  testWidgets('the target is in the question and a lesson can play it', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: true);
    expect(find.text('Hangisi Do?'), findsOneWidget);
    expect(find.text("Do'yu dinle"), findsOneWidget);
    expect(find.text('Sesleri dinle ve karşılaştır.'), findsOneWidget);
    for (final l in ['A', 'B', 'C']) {
      expect(find.bySemanticsLabel('Ses $l'), findsOneWidget);
    }
  });

  testWidgets(
    'reduced motion reveals reachable sound cards without a transition',
    (tester) async {
      Lang.en = false;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _open(
        tester,
        lesson: true,
        reveal: false,
        size: const Size(640, 1136),
        ratio: 2,
      );
      await tester.tap(find.bySemanticsLabel('Dinle'));
      await tester.pump();
      expect(find.bySemanticsLabel('Ses A'), findsOneWidget);
      await tester.ensureVisible(find.bySemanticsLabel('Ses C'));
      await tester.tap(find.bySemanticsLabel('Ses C'));
      await tester.pump();
      expect(
        find.byKey(const Key('quiz_find_submit')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'auditioning an option does not animate the reference as that sound',
    (tester) async {
      Lang.en = false;
      await _open(tester, lesson: true);
      await tester.tap(find.bySemanticsLabel('Ses B'));
      await tester.pump();
      // B's own lantern lights, not the closed one of the reference.
      final scene = tester.widget<NoteScene>(find.byType(NoteScene));
      expect(scene.onsets, [null, 0, null]);
      expect(scene.sound, isNotNull);
      expect(scene.mood, NoteMood.waiting);
      final scope = TrainerScope.of(tester.element(find.byType(QuizView)));
      expect(scope.audio.playing.value, isTrue);
      expect(scope.store.totalQuestions, 0);
    },
  );

  testWidgets('outside a lesson there is no reference to give it away', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: false);
    expect(find.byKey(const Key('quiz_find_reference')), findsNothing);
  });

  testWidgets('the button names the chosen key and answers with it', (
    tester,
  ) async {
    Lang.en = false;
    final q = await _open(tester, lesson: true);
    expect(find.byKey(const Key('quiz_find_submit')), findsNothing);
    await tester.tap(find.bySemanticsLabel('Ses B'));
    await tester.pump();
    expect(find.text("B'yi seç"), findsOneWidget);
    final right = String.fromCharCode(65 + q.correctIndex);
    await tester.tap(find.bySemanticsLabel('Ses $right'));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('quiz_find_submit')));
    await tester.tap(find.byKey(const Key('quiz_find_submit')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tam isabet!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'a small phone with large text fits the comparison after a miss',
    (tester) async {
      Lang.en = false;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final q = await _open(
        tester,
        lesson: true,
        size: const Size(750, 1334),
        ratio: 2,
      );
      final wrong = String.fromCharCode(65 + (q.correctIndex == 0 ? 1 : 0));
      await tester.tap(find.bySemanticsLabel('Ses $wrong'));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('quiz_find_submit')));
      await tester.tap(find.byKey(const Key('quiz_find_submit')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('quiz_review')), findsOneWidget);
      // "Next" is always on screen, never below the fold.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final next = find.byKey(const Key('quiz_next'));
      expect(next, findsOneWidget);
      expect(tester.getRect(next).bottom, lessThanOrEqualTo(screen.height));
      expect(tester.takeException(), isNull);
    },
  );
}
