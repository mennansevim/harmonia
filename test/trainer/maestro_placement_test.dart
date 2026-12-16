import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/placement.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/learn/placement_flow.dart';
import 'package:resonia/trainer/quiz/quiz.dart';
import 'package:resonia/trainer/quiz/quiz_view.dart';
import 'package:resonia/trainer/ui/maestro_hat.dart';

import 'trainer_app_test.dart' show memoryStore;

void main() {
  testWidgets(
    'completed rounds reveal the stored level and independent evidence',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final store = memoryStore();
      await store.load();
      store.koroRange = '60-72';
      for (var i = 0; i < 10; i++) {
        store.recordAnswer(TrainerKind.pitch, '0', i < 8);
      }
      final calls = <MethodCall>[];
      const channel = MethodChannel('vocalart/maestro_voice');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: TrainerAudio.silent(),
          child: const MaterialApp(
            home: PlacementFlow(
              trainer: TrainerKind.interval,
              level: ExperienceLevel.experienced,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('placement_start')));
      await tester.pump();
      final quiz = tester.widget<QuizView>(find.byType(QuizView));
      quiz.onFinished(
        QuizSummary([
          for (final q in quiz.questions.take(10)) AnswerRecord(q, true),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('placement_stop')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2200));
      final level = store.pathLevelOf(TrainerKind.interval);
      expect(level, 2);
      expect(find.text('Aralıklar · Yol seviyesi $level'), findsOneWidget);
      expect(
        find.text('Tamamladığın turlarda 10 soruda 10 doğru.'),
        findsOneWidget,
      );
      expect(find.text('İlk denemede 10 soruda 8 doğru'), findsOneWidget);
      expect(find.text('Do4 – Do5'), findsOneWidget);
      expect(
        calls.where((c) => c.method == 'announce').single.arguments['text'],
        'Aralıklar · Yol seviyesi $level',
      );
      await tester.pumpWidget(const SizedBox());
      expect(calls.last.method, 'stop');
    },
  );

  testWidgets('an interrupted first round keeps earlier placement', (
    tester,
  ) async {
    final store = memoryStore();
    await store.load();
    store.answers['placed'] = {'pitch': 'pitch-cp1'};
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        child: const MaterialApp(
          home: PlacementFlow(
            trainer: TrainerKind.pitch,
            level: ExperienceLevel.some,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('placement_start')));
    await tester.pump();
    tester.widget<QuizView>(find.byType(QuizView)).onExit!();
    await tester.pumpAndSettle();
    expect(find.byType(MaestroReveal), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Test tamamlanmadı'), findsOneWidget);
    expect(store.answers['placed'], {'pitch': 'pitch-cp1'});
  });

  testWidgets(
    'reduced motion reveals immediately with no invented measurements',
    (tester) async {
      final store = memoryStore();
      await store.load();
      store.koroRange = 'broken';
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: [
                  const MaestroReveal(verdict: 'Seviye 2 geçildi'),
                  MaestroProfile(store: store),
                ],
              ),
            ),
          ),
        ),
      );
      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: find.byType(MaestroReveal),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fade.opacity.value, 1);
      expect(find.text('Henüz ölçülmedi'), findsOneWidget);
      expect(find.text('Henüz yeterli yanıt yok'), findsOneWidget);
    },
  );
}
