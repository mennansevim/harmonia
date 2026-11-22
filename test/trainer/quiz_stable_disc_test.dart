// User report 2026-11-22: the listen disc moved up when the "Farkı dinle"
// card came in under it. The answer slot now keeps one height.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

void main() {
  final lang = Lang.en;
  tearDown(() => Lang.en = lang);

  testWidgets('the disc stays put through a miss and the next question', (
    tester,
  ) async {
    Lang.en = false;
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    final gen = QuizGenerator(
      const QuizConfig(trainer: TrainerKind.chord, pool: ['maj', 'min']),
      random: math.Random(3),
    );
    final questions = [gen.identify(), gen.identify()];
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => QuizView(
              title: 't',
              questions: questions,
              forceHints: true,
              onFinished: (_) {},
            ),
          ),
        );
    await settle(tester);

    final before = tester.getCenter(find.byType(ListenDisc));
    final q = questions.first;
    final wrong = q.options.firstWhere((o) => o != q.answer);
    await tester.tap(find.text(itemLabel(TrainerKind.chord, wrong)).first);
    await settle(tester, 400);
    expect(find.byKey(const Key('quiz_review')), findsOneWidget);
    expect(tester.getCenter(find.byType(ListenDisc)), before);

    await tester.tap(find.text('Sonraki soru'));
    await settle(tester, 400);
    expect(find.byKey(const Key('quiz_review')), findsNothing);
    expect(tester.getCenter(find.byType(ListenDisc)).dy, before.dy);
    expect(tester.takeException(), isNull);
  });
}
