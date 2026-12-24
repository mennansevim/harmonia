// DESIGN-27: where the learner is (stage line, "Buradasın" on the path,
// skill and lesson in the quiz crumb) and the encouraging helper after two
// first-try misses in a row, in lessons only.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/curriculum.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/skill_screen.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';
import 'package:resonia/trainer/ui/jelly_stage.dart';
import 'package:resonia/trainer/ui/mascot_catalog.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

final _cheer = find.byKey(const Key('quiz_review_cheer'));

Future<NavigatorState> _boot(
  WidgetTester tester, {
  bool showMascot = true,
  bool started = false,
}) async {
  final view = tester.view;
  view.physicalSize = const Size(1170, 2532);
  view.devicePixelRatio = 3;
  addTearDown(view.reset);
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  store.showMascot = showMascot;
  if (started) {
    store.completeNode(trainerPaths[TrainerKind.pitch]!.nodes.first, 1);
  }
  await tester.pumpWidget(app(store));
  await settle(tester);
  return tester.state<NavigatorState>(find.byType(Navigator).first);
}

Future<List<QuizQuestion>> _quiz(
  WidgetTester tester, {
  required bool lesson,
  bool showMascot = true,
}) async {
  final nav = await _boot(tester, showMascot: showMascot);
  final gen = QuizGenerator(
    const QuizConfig(trainer: TrainerKind.pitch, pool: ['0', '2', '4']),
    random: math.Random(3),
  );
  final questions = [for (var i = 0; i < 3; i++) gen.yesNo(target: '0')];
  nav.push(
    MaterialPageRoute<void>(
      builder: (_) => QuizView(
        title: 't',
        questions: questions,
        forceHints: lesson,
        record: false,
        onFinished: (_) {},
      ),
    ),
  );
  await settle(tester);
  return questions;
}

Future<void> _miss(WidgetTester tester, QuizQuestion q) async {
  await tester.tap(find.bySemanticsLabel(q.isMatch ? 'Hayır' : 'Evet'));
  await settle(tester, 300);
}

Future<void> _nextQuestion(WidgetTester tester) async {
  await tester.tap(find.text('Sonraki soru'));
  await settle(tester, 300);
}

void main() {
  final lang = Lang.en;
  setUp(() => Lang.en = false);
  tearDown(() => Lang.en = lang);

  group('stages', () {
    final path = trainerPaths[TrainerKind.pitch]!;
    test('a node before the first checkpoint is in stage 1', () {
      expect(path.stageOf(path.nodes.first.id), 1);
    });
    test('the checkpoint closes its stage; the next node opens stage 2', () {
      final i = path.nodes.indexWhere((n) => n.kind == NodeKind.checkpoint);
      expect(path.stageOf(path.nodes[i].id), 1);
      expect(path.stageOf(path.nodes[i + 1].id), 2);
      expect(path.stageNodes(1).last.kind, NodeKind.checkpoint);
      expect(path.stageNodes(1).length, i + 1);
    });
  });

  testWidgets('the lesson helper shows from the second miss in a row', (
    tester,
  ) async {
    final qs = await _quiz(tester, lesson: true);
    await _miss(tester, qs[0]);
    expect(find.byKey(const Key('quiz_review')), findsOneWidget);
    expect(_cheer, findsNothing);
    await _nextQuestion(tester);
    await _miss(tester, qs[1]);
    expect(_cheer, findsOneWidget);
    expect(find.text('Sorun değil, farkı dinle'), findsOneWidget);
  });

  testWidgets('the review card keeps its height when the helper comes in', (
    tester,
  ) async {
    final qs = await _quiz(tester, lesson: true);
    await _miss(tester, qs[0]);
    final before = tester.getRect(find.byType(JellyStage));
    await _nextQuestion(tester);
    await _miss(tester, qs[1]);
    expect(_cheer, findsOneWidget);
    expect(tester.getRect(find.byType(JellyStage)), before);
  });

  testWidgets('no helper when the learner turned it off', (tester) async {
    final qs = await _quiz(tester, lesson: true, showMascot: false);
    await _miss(tester, qs[0]);
    await _nextQuestion(tester);
    await _miss(tester, qs[1]);
    expect(find.byKey(const Key('quiz_review')), findsOneWidget);
    expect(_cheer, findsNothing);
    expect(find.byType(MascotView), findsNothing);
  });

  testWidgets('outside lessons the quiz never shows the helper', (
    tester,
  ) async {
    final qs = await _quiz(tester, lesson: false);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel(qs[i].isMatch ? 'Hayır' : 'Evet'));
      await settle(tester, 300);
      expect(_cheer, findsNothing);
      if (find.text('Sonraki soru').evaluate().isNotEmpty) {
        await _nextQuestion(tester);
      } else {
        await settle(tester, 1200);
      }
    }
  });

  for (final started in [false, true]) {
    testWidgets('the path marks ${started ? 'continued' : 'new'} learning', (
      tester,
    ) async {
      final nav = await _boot(tester, started: started);
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const SkillScreen(trainer: TrainerKind.pitch),
        ),
      );
      await settle(tester, 1200);
      expect(find.byKey(const Key('path_here')), findsOneWidget);
      expect(
        find.text(started ? 'BURADASIN' : 'HADİ BAŞLAYALIM'),
        findsOneWidget,
      );
      expect(
        find.text(started ? 'HADİ BAŞLAYALIM' : 'BURADASIN'),
        findsNothing,
      );
      final line = tester.widget<Text>(
        find.byKey(const Key('skill_stage_line')),
      );
      final stageSize = trainerPaths[TrainerKind.pitch]!.stageNodes(1).length;
      expect(line.data, 'BASAMAK 1 · ${started ? 1 : 0} / $stageSize DERS');
    });
  }
}
