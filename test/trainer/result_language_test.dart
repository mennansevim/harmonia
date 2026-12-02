// WIDE-03: plain result and one next step. Completed ≠ skill gained,
// wrong ≠ not measured, XP ≠ skill. Scores and thresholds are unchanged.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/session_end.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle, tapKey;

const _config = QuizConfig(
  trainer: TrainerKind.pitch,
  pool: ['0', '7'],
  length: 4,
);

QuizSummary _summary(int correct) {
  final questions = QuizGenerator(_config).session();
  return QuizSummary([
    for (var i = 0; i < questions.length; i++)
      AnswerRecord(questions[i], i < correct),
  ]);
}

QuizSummary _twoMixedSounds() => QuizSummary([
  for (final answer in ['0', '7'])
    AnswerRecord(
      QuizQuestion.identify(
        trainer: TrainerKind.pitch,
        answer: answer,
        options: const ['0', '7'],
        sound: const SoundSpec([]),
      ),
      false,
    ),
]);

LessonNode _node(NodeKind kind) =>
    trainerPaths[TrainerKind.pitch]!.nodes.firstWhere((n) => n.kind == kind);

Future<TrainerStore> _show(
  WidgetTester tester,
  QuizSummary summary, {
  LessonNode? node,
  bool passed = true,
}) async {
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  await tester.pumpWidget(app(store));
  await settle(tester);
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<void>(
          builder: (_) => SessionEnd(
            summary: summary,
            node: node,
            passed: passed,
            retryConfig: _config,
            onDone: () {},
          ),
        ),
      );
  await settle(tester);
  return store;
}

Future<void> _openDetails(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('session_details')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tapKey(tester, 'session_details');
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

  testWidgets('a weak lesson is still completed; accuracy is told apart', (
    tester,
  ) async {
    await _show(tester, _summary(1), node: _node(NodeKind.lesson));
    expect(find.text('Ders tamamlandı'), findsOneWidget);
    expect(find.text('Bu ders bir tur daha istiyor'), findsNothing);
    expect(find.textContaining('Sıradaki ders açıldı.'), findsOneWidget);
    expect(find.text('BU TURDA'), findsOneWidget);
    expect(find.text('%25 ilk denemede doğru'), findsOneWidget);
    // DESIGN-46: three counts; the misses are open from the card.
    final score = tester.widget<Text>(find.byKey(const Key('session_score')));
    final missed = tester.widget<Text>(find.byKey(const Key('session_missed')));
    expect((score.data, missed.data), ('1', '3'));
    await tester.tap(find.byKey(const Key('session_mistakes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session_mistakes_sheet')), findsOneWidget);
    // No "skill improved" wording anywhere on the result.
    expect(find.textContaining('gelişti'), findsNothing);
    expect(find.textContaining('beceri'), findsNothing);
  });

  testWidgets('a retry find is shown apart and never scored', (tester) async {
    final questions = QuizGenerator(_config).session();
    final summary = QuizSummary([
      AnswerRecord(questions[0], true),
      AnswerRecord(questions[1], false, recovered: true),
      AnswerRecord(questions[2], false),
      AnswerRecord(questions[3], true),
    ]);
    expect((summary.correct, summary.recovered, summary.missed), (2, 1, 1));
    await _show(tester, summary);
    String count(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    expect(
      (
        count('session_score'),
        count('session_recovered'),
        count('session_missed'),
      ),
      ('2', '1', '1'),
    );
    // The retry find does not lift the first-try share.
    expect(find.text('%50 ilk denemede doğru'), findsOneWidget);
  });

  testWidgets('XP leaves the headline and is labelled practice points', (
    tester,
  ) async {
    await _show(tester, _summary(3));
    expect(find.text('XP'), findsNothing);
    // One summary line replaces the chips that repeated the ring.
    expect(find.text('%75 ilk denemede doğru'), findsOneWidget);
    await _openDetails(tester);
    expect(
      find.text('+32 XP · pratik puanı, beceri ölçümü değil'),
      findsOneWidget,
    );
  });

  testWidgets('one next step: the misses first, the result stays recorded '
      'once', (tester) async {
    final store = await _show(tester, _summary(2));
    final next = find.byKey(const Key('session_next'));
    expect(next, findsOneWidget);
    expect(find.text('SONRAKİ ADIM'), findsOneWidget);
    expect(find.text('Karışanları kısa tekrarla çalış'), findsOneWidget);
    expect(
      find.descendant(
        of: next,
        matching: find.byKey(const Key('retry_missed')),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Karışanları tekrar et',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Yanlışları tekrar et',
      ),
      findsNothing,
    );
    // The screen keeps a single primary action.
    expect(find.byType(BigButton), findsOneWidget);
    expect(store.xp, 0);
  });

  testWidgets('multiple mix-ups stay observational, not error-labelled', (
    tester,
  ) async {
    await _show(tester, _twoMixedSounds());
    expect(find.textContaining('toplam 2 seste ayrım karıştı'), findsOneWidget);
    expect(find.textContaining('hata var'), findsNothing);
    expect(find.textContaining('mistakes on'), findsNothing);
  });

  testWidgets('with no misses the next step is the next lesson', (
    tester,
  ) async {
    await _show(tester, _summary(4));
    expect(find.text('Tüm sesler ilk denemede doğru'), findsOneWidget);
    expect(find.byKey(const Key('retry_missed')), findsNothing);
    expect(find.textContaining('Sıradaki: '), findsOneWidget);
  });

  testWidgets('no answers: not measured, no score, no wrong answers', (
    tester,
  ) async {
    await _show(tester, QuizSummary(const []));
    expect(find.text('Bu turda yanıt kaydedilmedi'), findsOneWidget);
    expect(find.byKey(const Key('session_score')), findsNothing);
    expect(find.text('BU TURDA'), findsNothing);
    expect(find.text('PUANSIZ'), findsOneWidget);
    expect(
      find.text('Yanıt olmadığı için doğru ya da yanlış sayılmadı.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('session_next')), findsNothing);
    expect(find.textContaining('karıştı'), findsNothing);
  });

  testWidgets('a failed checkpoint states its threshold, offers no lesson', (
    tester,
  ) async {
    await _show(
      tester,
      _summary(2),
      node: _node(NodeKind.checkpoint),
      passed: false,
    );
    expect(find.text('Ara durak için %80 gerekiyor'), findsOneWidget);
    expect(find.textContaining('Sıradaki: '), findsNothing);
  });

  testWidgets('progress says the level counts practice, not skill', (
    tester,
  ) async {
    final store = memoryStore({
      'onboardingDone': true,
      'setupDone': true,
      'xp': 4200,
    });
    await store.load();
    await tester.pumpWidget(app(store));
    await settle(tester);
    await tapKey(tester, 'tab_2');
    expect(find.textContaining('PRATİK SEVİYESİ 4'), findsOneWidget);
    expect(find.byKey(const Key('level_scope')), findsOneWidget);
    expect(find.text('Beceriler'), findsNothing);
  });
}
