import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/ranking/ranking_controller.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/perception/pitch_comparison.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/learning_package.dart';
import 'package:resonia/trainer/home/today_steps.dart';
import 'package:resonia/trainer/learn/listen_result.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/ranking/ranking_scope.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/fake_clip_player.dart';
import '../support/fake_ranking_backend.dart';
import '../support/tour_fonts.dart';
import 'trainer_app_test.dart' show packageStore, tapKey;

/// The finished listening round (user decision 2026-12-22): score, marks,
/// where the step stands, what was missed.
class _FullHistory extends InMemoryResultHistory {
  @override
  Future<RecordOutcome> record(ResultHistoryEntry entry) async =>
      RecordOutcome.storageFull;
}

void main() {
  const seed = 7;
  const stepId = 'music-intro.l1.s1';
  late FakeClipPlayer player;
  late TrainerStore store;
  late RankingController ranking;
  late PackageStep step;

  setUp(() async {
    Lang.en = false;
    store = packageStore();
    await store.load();
    ranking = RankingController(
      persistence: MemoryRankingPersistence(),
      backend: FakeRankingBackend(),
      canUseAccount: () => true,
    );
    step = musicIntro.levels
        .expand((l) => l.steps)
        .firstWhere((s) => s.id == stepId);
    packagePlayerOverride = () => player;
    packageRandomOverride = () => Random(seed);
  });
  tearDown(() {
    packagePlayerOverride = null;
    packageRandomOverride = null;
    Lang.en = false;
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    ResultHistoryRepository? history,
    Size size = const Size(390, 844),
    double text = 1,
  }) async {
    player = FakeClipPlayer()..end.complete();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        history: history ?? InMemoryResultHistory(),
        liveAudio: false,
        child: RankingScope(
          controller: ranking,
          child: MaterialApp(theme: trainerTheme(), home: page),
        ),
      ),
    );
    await tester.pump();
  }

  Widget stepPage() => PackagePracticePage(package: musicIntro, step: step);

  PitchPairRound expected() => PitchPairRound(
    draftPitchLevels.firstWhere((l) => l.exerciseId == step.task!.exerciseId),
    Random(seed),
  );

  /// Plays the round; the questions in [wrong] get the other answer.
  Future<void> play(WidgetTester tester, {Set<int> wrong = const {}}) async {
    final round = expected();
    for (var i = 0; i < round.length; i++) {
      // On the disc itself: with large text the widget's middle is its caption.
      final disc = find.byKey(const Key('listen_play'));
      await tester.ensureVisible(disc);
      await tester.pump();
      await tester.tapAt(tester.getRect(disc).topCenter + const Offset(0, 36));
      await tester.pump(const Duration(milliseconds: 300));
      final right = round.correctOf(i);
      await tapKey(
        tester,
        'listen_option_${wrong.contains(i) ? 1 - right : right}',
        settleMs: 200,
      );
      await tapKey(tester, 'listen_next', settleMs: 300);
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;
  String label(WidgetTester tester, String key) =>
      tester.widget<BigButton>(find.byKey(Key(key))).label;

  testWidgets('a clean round: score, one mark per question, day 1 of 2', (
    tester,
  ) async {
    await pump(tester, stepPage());
    await play(tester);
    final n = expected().length;
    expect(find.text('$n/$n  doğru', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('listen_marks')), findsOneWidget);
    expect(find.text('Temiz tur!'), findsOneWidget);
    expect(text(tester, 'listen_criterion'), contains('Ölçüt (taslak)'));
    expect(find.text('1. gün tamam'), findsOneWidget);
    expect(find.byKey(const Key('listen_misses')), findsNothing);
    // Outside today's walk there is no named next step to promise.
    expect(label(tester, 'listen_done'), 'Devam et');
    expect(
      find.byKey(const Key('listen_done')).hitTestable(),
      findsOneWidget,
      reason: 'the way on needs no scrolling',
    );
  });

  testWidgets('the second clean day finishes the exercise', (tester) async {
    store
        .ledgerOf(musicIntroId)
        .addPractice(stepId, attemptId: 'a', day: '2026-01-05', clean: true);
    await pump(tester, stepPage());
    await play(tester);
    expect(find.text('Bu çalışma tamam'), findsOneWidget);
    expect(find.text('1. gün tamam'), findsNothing);
  });

  testWidgets('a round below the rule claims no day; its misses can be heard', (
    tester,
  ) async {
    await pump(tester, stepPage());
    final n = expected().length;
    await play(tester, wrong: {0, 2});
    expect(find.text('${n - 2}/$n  doğru', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('listen_days')), findsNothing);
    expect(find.text('Temiz tur!'), findsNothing);
    expect(find.textContaining('ölçüte ulaşmadın'), findsOneWidget);
    expect(label(tester, 'listen_again'), 'Bir tur daha');

    expect(text(tester, 'listen_miss_title'), 'Kaçırdığın: 1. soru');
    final names = ['Daha pes', 'Daha tiz'];
    final said = text(tester, 'listen_miss_text');
    expect(names.where(said.contains).length, 2, reason: said);
    expect(said, contains('Senin cevabın: '));
    final plays = player.calls.where((c) => c == 'play').length;
    await tapKey(tester, 'compare_chosen', settleMs: 200);
    await tapKey(tester, 'compare_correct', settleMs: 200);
    expect(player.calls.where((c) => c == 'play').length, plays + 2);
    await tapKey(tester, 'listen_miss_next', settleMs: 200);
    expect(text(tester, 'listen_miss_title'), 'Kaçırdığın: 3. soru');

    // A fresh round starts clean and is playable at once.
    await tapKey(tester, 'listen_again', settleMs: 300);
    expect(find.byKey(const Key('listen_score')), findsNothing);
    expect(find.byKey(const Key('listen_play')), findsOneWidget);
  });

  testWidgets('a round that could not be saved claims no day', (tester) async {
    await pump(tester, stepPage(), history: _FullHistory());
    await play(tester);
    expect(find.textContaining('kaydedilemedi'), findsOneWidget);
    expect(find.byKey(const Key('listen_days')), findsNothing);
    expect(store.ledgerOf(musicIntroId).passed(stepId), isFalse);
  });

  testWidgets('inside today\'s walk the button names the next step and the '
      'strip stops saying "skip"', (tester) async {
    await pump(
      tester,
      TodayStepFrame(
        position: 1,
        count: 2,
        next: 'Nefes',
        isDone: () => store.packageDoneToday,
        child: stepPage(),
      ),
    );
    expect(find.text('Atla'), findsOneWidget);
    await play(tester);
    expect(label(tester, 'listen_done'), 'Sıradaki: Nefes');
    expect(find.text('Atla'), findsNothing);
    expect(find.text('Sıradaki'), findsOneWidget);
  });

  testWidgets('accuracy and time shrink to one line and are still recorded', (
    tester,
  ) async {
    await pump(tester, stepPage());
    await play(tester);
    expect(find.byKey(const Key('rank_line')), findsOneWidget);
    expect(find.byKey(const Key('rank_card')), findsNothing);
    expect(ranking.best, hasLength(1));
    await tapKey(tester, 'rank_line');
    expect(find.byKey(const Key('rank_card')), findsOneWidget);
    expect(find.textContaining('Bu tur: '), findsOneWidget);
  });

  testWidgets('a level check has no step days to show', (tester) async {
    await pump(
      tester,
      // Built in the tree: the exercise takes its player when it is made.
      Builder(
        builder: (_) => packageExercise(
          step.task!,
          title: 'Kontrol',
          history: InMemoryResultHistory(),
          inCheck: true,
        ),
      ),
    );
    await play(tester);
    expect(find.byKey(const Key('listen_score')), findsOneWidget);
    expect(find.byKey(const Key('listen_days')), findsNothing);
    expect(find.byKey(const Key('listen_again')), findsNothing);
  });

  testWidgets('a timeout says so and offers only the right sound', (
    tester,
  ) async {
    CompareSide? side;
    await pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: ListenRoundResult(
            correct: 1,
            marks: const [ListenMark.right, ListenMark.timeout],
            grade: null,
            canRestart: true,
            criterion: '',
            saveFailed: false,
            cleanDays: null,
            misses: const [
              ListenMiss(
                item: 1,
                notes: [220, 330],
                correct: 'Tam ses',
                chosen: null,
              ),
            ],
            playing: null,
            onPlay: (_, s) => side = s,
            onLeaveMiss: () {},
            rank: const SizedBox(),
          ),
        ),
      ),
    );
    expect(text(tester, 'listen_miss_text'), 'Doğrusu: Tam ses\nSüre doldu');
    expect(find.byKey(const Key('compare_chosen')), findsNothing);
    await tapKey(tester, 'compare_correct', settleMs: 100);
    expect(side, CompareSide.correct);
    expect(
      find.bySemanticsLabel('1. soru doğru, 2. soru süre doldu'),
      findsOneWidget,
    );
  });

  testWidgets('English', (tester) async {
    Lang.en = true;
    await pump(tester, stepPage());
    final n = expected().length;
    await play(tester, wrong: {1});
    expect(find.text('${n - 1}/$n  correct', findRichText: true), findsOne);
    expect(text(tester, 'listen_miss_title'), 'You missed question 2');
    expect(text(tester, 'listen_miss_text'), contains('You said: '));
  });

  for (final scale in [1.0, 1.35, 2.0]) {
    testWidgets('fits a small phone at text $scale', (tester) async {
      await tester.runAsync(loadTourFonts);
      await pump(tester, stepPage(), size: const Size(320, 640), text: scale);
      await play(tester, wrong: {0, 1});
      expect(tester.takeException(), isNull);
      for (final key in ['listen_again', 'listen_done']) {
        expect(find.byKey(Key(key)).hitTestable(), findsOneWidget, reason: key);
      }
      await tester.ensureVisible(find.byKey(const Key('rank_line')));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
