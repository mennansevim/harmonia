// DESIGN-20: the "Hangisi Do?" question with ivory keys A/B/C.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Future<QuizQuestion> _open(
  WidgetTester tester, {
  required bool lesson,
  Size size = const Size(1170, 2532),
  double ratio = 3,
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
            questions: [q],
            forceHints: lesson,
            onFinished: (_) {},
          ),
        ),
      );
  await settle(tester);
  return q;
}

void main() {
  final lang = Lang.en;
  tearDown(() => Lang.en = lang);

  testWidgets('the target is in the question and a lesson can play it', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: true);
    expect(find.text('Hangisi Do?'), findsOneWidget);
    expect(find.text("Do'yu dinle"), findsOneWidget);
    expect(find.text('Tuşlara dokun, sesleri karşılaştır.'), findsOneWidget);
    for (final l in ['A', 'B', 'C']) {
      expect(find.bySemanticsLabel('Ses $l'), findsOneWidget);
    }
  });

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
    expect(find.text('Bir tuş seç'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ses B'));
    await tester.pump();
    expect(find.text("B'yi seç"), findsOneWidget);
    final right = String.fromCharCode(65 + q.correctIndex);
    await tester.tap(find.bySemanticsLabel('Ses $right'));
    await tester.pump();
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
      await tester.tap(find.byKey(const Key('quiz_find_submit')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('quiz_review')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
