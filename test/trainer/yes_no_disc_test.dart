// DESIGN-21: the yes/no question has a centred title, a sun disc whose
// ring fills while the sound plays, and (in a lesson) a playable target.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

Future<List<QuizQuestion>> _open(
  WidgetTester tester, {
  required bool lesson,
  int count = 1,
}) async {
  final view = tester.view;
  view.physicalSize = const Size(1170, 2532);
  view.devicePixelRatio = 3;
  addTearDown(view.reset);
  final store = memoryStore({'onboardingDone': true, 'setupDone': true});
  await store.load();
  await tester.pumpWidget(app(store));
  await settle(tester);
  final gen = QuizGenerator(
    const QuizConfig(trainer: TrainerKind.pitch, pool: ['0', '2', '4']),
    random: math.Random(3),
  );
  final questions = [for (var i = 0; i < count; i++) gen.yesNo(target: '0')];
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(
        MaterialPageRoute<void>(
          builder: (_) => QuizView(
            title: 't',
            questions: questions,
            forceHints: lesson,
            onFinished: (_) {},
          ),
        ),
      );
  await settle(tester);
  return questions;
}

Future<void> _answerRight(WidgetTester tester, QuizQuestion q) async {
  await tester.tap(find.bySemanticsLabel(q.isMatch ? 'Evet' : 'Hayır'));
  await tester.pump();
}

void main() {
  final lang = Lang.en;
  tearDown(() => Lang.en = lang);

  testWidgets('the title is centred; an untimed echo disc has no ring', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: true);
    final title = tester.widget<Text>(find.byKey(const Key('quiz_status')));
    expect(title.data, 'Duyduğun bu mu?');
    expect(title.textAlign, TextAlign.center);
    // DESIGN-25 echo rings: only a timed question or a right answer
    // draws the thin ring.
    expect(find.byKey(const Key('listen_disc_echo')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ListenDisc),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
  });

  testWidgets('an initially playing disc waits for inherited motion settings', (
    tester,
  ) async {
    final playing = ValueNotifier<bool>(true);
    addTearDown(playing.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ListenDisc(
          color: Colors.amber,
          playing: playing,
          playLength: () => const Duration(seconds: 1),
          onTap: () {},
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    // A sound already playing ripples the echo rings from the first frame.
    expect(find.byKey(const Key('listen_disc_ripples')), findsOneWidget);
    playing.value = false;
    await tester.pump();
    expect(find.byKey(const Key('listen_disc_ripples')), findsNothing);
  });

  testWidgets('the first-listen halo breathes three times, then rests', (
    tester,
  ) async {
    final playing = ValueNotifier<bool>(false);
    addTearDown(playing.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: ListenDisc(color: Colors.blue, playing: playing, onTap: () {}),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.hasRunningAnimations, isTrue);
    // Settles on its own: a cue, not an endless loop.
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a lesson lets the named sound be heard, a test does not', (
    tester,
  ) async {
    Lang.en = false;
    await _open(tester, lesson: true);
    expect(find.byKey(const Key('quiz_target_play')), findsOneWidget);
    expect(find.bySemanticsLabel("Do'yu dinle"), findsOneWidget);
  });

  testWidgets('outside a lesson the target is only a label', (tester) async {
    Lang.en = false;
    await _open(tester, lesson: false);
    expect(find.byKey(const Key('quiz_target_play')), findsNothing);
  });

  testWidgets('a right answer closes the ring into a green tick', (
    tester,
  ) async {
    Lang.en = false;
    final qs = await _open(tester, lesson: false);
    await _answerRight(tester, qs.first);
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.widget<ListenDisc>(find.byType(ListenDisc)).celebrate, true);
    expect(find.bySemanticsLabel('Doğru'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('first-try answers in a row show the streak chip', (
    tester,
  ) async {
    Lang.en = false;
    final qs = await _open(tester, lesson: false, count: 3);
    expect(find.byKey(const Key('quiz_streak')), findsNothing);
    await _answerRight(tester, qs[0]);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('quiz_streak')), findsNothing);
    await _answerRight(tester, qs[1]);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('2 üst üste'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
