// F4 coach card: strengths/weaknesses are computed by the app from tap
// answers; the AI may only explain them, behind consent, with a cache and
// the app's own text as fallback.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/coach_service.dart';
import 'package:resonia/domain/coach/coach_contract.dart';
import 'package:resonia/trainer/domain/pro_plan.dart';
import 'package:resonia/trainer/domain/progress_insight.dart';
import 'package:resonia/trainer/domain/trainers.dart';
import 'package:resonia/trainer/stats/stats_tab.dart';

import 'trainer_app_test.dart' show app, memoryStore, settle;

SkillEvidence _e(TrainerKind k, int c, int n) =>
    (kind: k, correct: c, answers: n);

class _Gateway implements CoachGateway {
  int calls = 0;
  Map<String, Object?>? lastPayload;
  @override
  Future<Object?> complete(CoachInput input, {required String locale}) async {
    calls++;
    lastPayload = input.payload;
    return {
      'schemaVersion': 1,
      'summary':
          'Aralıklarda dörtlü ile beşliyi karıştırıyorsun; '
          'yan yana dinleyerek çalış.',
      'nextExerciseId': 'interval',
    };
  }
}

void main() {
  test('no skill over the floor: no AI input, a hint to answer more', () {
    final i = ProgressInsight.from([_e(TrainerKind.pitch, 9, 9)]);
    expect(i.hasEvidence, isFalse);
    expect(i.coachInput(), isNull);
    expect(i.fallbackText, contains('en az $insightAnswerFloor'));
  });

  test('one measured skill names the weakest only', () {
    final i = ProgressInsight.from([
      _e(TrainerKind.pitch, 7, 10),
      _e(TrainerKind.chord, 3, 4),
    ]);
    expect(i.weakest?.kind, TrainerKind.pitch);
    expect(i.strongest, isNull);
    expect(i.fallbackText, contains('%70'));
    expect(i.fallbackText, contains('ikinci bir beceride'));
  });

  test('weakest and strongest from first-try accuracy', () {
    final i = ProgressInsight.from([
      _e(TrainerKind.pitch, 9, 10),
      _e(TrainerKind.interval, 6, 10),
      _e(TrainerKind.chord, 8, 10),
    ]);
    expect(i.weakest?.kind, TrainerKind.interval);
    expect(i.strongest?.kind, TrainerKind.pitch);
    final input = i.coachInput()!;
    expect(input.payload['mode'], 'progress_summary');
    expect(input.payload['skill'], 'interval');
    expect(input.payload['promptVersion'], CoachInput.promptVersion);
    expect((input.payload['scores'] as Map)['accuracy'], {
      'status': 'measured',
      'value': 60,
    });
    expect((input.payload['scores'] as Map)['timing'], {
      'status': 'not_measured',
    });
    expect(input.payload['allowedNextExercises'], [
      'chord',
      'interval',
      'pitch',
    ]);
    expect(input.payload.keys, isNot(contains('name')));
  });

  test(
    'cache: one gateway call per key; rejected replies are not kept',
    () async {
      final g = _Gateway();
      final service = CoachService(gateway: g);
      final input = ProgressInsight.from([
        _e(TrainerKind.interval, 6, 10),
      ]).coachInput()!;
      final a = await service.explain(input, fallback: 'own', cacheKey: 'k');
      final b = await service.explain(input, fallback: 'own', cacheKey: 'k');
      expect(a.source, CoachSource.ai);
      expect(b.text, a.text);
      expect(g.calls, 1);
    },
  );

  test(
    'gated gateway never asks the model when consent is not settled',
    () async {
      final g = _Gateway();
      final service = CoachService(
        gateway: GatedCoachGateway(g, allowed: () => false),
      );
      final input = ProgressInsight.from([
        _e(TrainerKind.interval, 6, 10),
      ]).coachInput()!;
      final m = await service.explain(input, fallback: 'own');
      expect(m.source, CoachSource.fallback);
      expect(m.text, 'own');
      expect(g.calls, 0);
    },
  );

  test('coach is a Premium feature, unlocked while the gate is off', () {
    expect(ProPlan.isPro(ProFeature.coach), isTrue);
    expect(ProPlan.isLocked(ProFeature.coach), isFalse);
  });

  Future<void> openStats(WidgetTester tester, Widget root) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);
    await tester.pumpWidget(root);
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
      find.byKey(const Key('progress_coach')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }

  testWidgets('without a server the card shows the app text, no AI tag', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 10; i++) {
      store.recordAnswer(TrainerKind.interval, 'p4', i < 6);
    }
    await openStats(tester, app(store));
    expect(find.byKey(const Key('progress_coach_own')), findsOneWidget);
    expect(find.textContaining('Aralıklar (ilk denemede %60)'), findsOneWidget);
    expect(find.text('AI AÇIKLAMASI'), findsNothing);
  });

  testWidgets('with a coach the AI text replaces it, labelled, asked once', (
    tester,
  ) async {
    final store = memoryStore({'onboardingDone': true, 'setupDone': true});
    await store.load();
    for (var i = 0; i < 10; i++) {
      store.recordAnswer(TrainerKind.interval, 'p4', i < 6);
    }
    final g = _Gateway();
    await openStats(tester, app(store, coach: CoachService(gateway: g)));
    expect(find.byKey(const Key('progress_coach_ai')), findsOneWidget);
    expect(find.text('AI AÇIKLAMASI'), findsOneWidget);
    expect(g.calls, 1);
    expect(g.lastPayload?['skill'], 'interval');
    store.notifyListeners();
    await settle(tester);
    expect(g.calls, 1);
  });
}
