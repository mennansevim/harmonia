import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/application/listen_choice_controller.dart';
import 'package:resonia/application/ranking/ranking_backend.dart';
import 'package:resonia/application/ranking/ranking_controller.dart';
import 'package:resonia/application/result_history.dart';
import 'package:resonia/domain/lang.dart';
import 'package:resonia/domain/ranking/daily_challenge.dart';
import 'package:resonia/domain/ranking/melody_duel.dart';
import 'package:resonia/infrastructure/ranking/supabase_duel_backend.dart';
import 'package:resonia/domain/ranking/ranked_attempt.dart';
import 'package:resonia/domain/ranking/seeded_random.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/learn/package_flow.dart';
import 'package:resonia/trainer/koro/melody_echo.dart';
import 'package:resonia/trainer/ranking/daily_challenge_view.dart';
import 'package:resonia/trainer/ranking/duel_screen.dart';
import 'package:resonia/trainer/ranking/ranking_scope.dart';
import 'package:resonia/trainer/ranking/ranking_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/fake_clip_player.dart';
import '../support/fake_duel_backend.dart';
import '../support/fake_ranking_backend.dart';
import 'trainer_app_test.dart' show packageStore;

/// RANK-01 screens: the daily challenge, the result card and the rankings
/// screen, over an in-memory board.
void main() {
  late TrainerStore store;
  late FakeRankingBackend server;
  late RankingController ranking;
  var allowed = true;

  setUp(() async {
    Lang.en = false;
    store = packageStore();
    await store.load();
    server = FakeRankingBackend();
    allowed = true;
    ranking = RankingController(
      persistence: MemoryRankingPersistence(),
      backend: server,
      canUseAccount: () => allowed,
    );
  });
  tearDown(() => packagePlayerOverride = null);

  Future<void> pump(WidgetTester tester, Widget home) async {
    // Made inside the test's fake clock, so its finished sound is heard.
    final player = FakeClipPlayer()..end.complete();
    packagePlayerOverride = () => player;
    tester.view.physicalSize = const Size(390 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TrainerScope(
        store: store,
        audio: TrainerAudio.silent(),
        history: InMemoryResultHistory(),
        liveAudio: false,
        child: RankingScope(
          controller: ranking,
          child: MaterialApp(home: home),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Plays the day's round to the end; [wrong] items get a wrong answer.
  Future<void> playChallenge(
    WidgetTester tester,
    ChallengeTier tier, {
    int wrong = 0,
  }) async {
    final level = dailyChallengeLevel(store.now, tier);
    final round = MixedChoiceRound(
      level,
      SeededRandom(challengeSeed(store.now, tier)),
    );
    for (var i = 0; i < round.length; i++) {
      await tap(tester, 'listen_play');
      // The sound "ends" at once; answers open after the listen animation.
      await tester.pump(const Duration(seconds: 2));
      final options = level.optionCount(round.kindOf(i));
      final pick = i < wrong
          ? (round.correctOf(i) + 1) % options
          : round.correctOf(i);
      await tap(tester, 'listen_option_$pick');
      await tap(tester, 'listen_next');
    }
  }

  testWidgets('the daily challenge: the same items, counted for the day, '
      'ranked among those who tried', (tester) async {
    await ranking.join('Ada');
    final tier = challengeTierOf(store);
    final id = challengeId(store.now, tier);
    server.seed(
      id,
      'Bora',
      RankedAttempt(correct: 8, total: 8, answerMs: 1, at: DateTime.utc(2026)),
    );
    await pump(tester, DailyChallengePage(day: store.now, tier: tier));
    expect(find.text('Günün meydan okuması'), findsOneWidget);
    await playChallenge(tester, tier, wrong: 1);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('listen_score')), findsOneWidget);
    // Compared, not graded: no pass/fail line.
    expect(find.textContaining('Temiz tur'), findsNothing);
    expect(find.textContaining('ölçüte ulaşmadın'), findsNothing);
    expect(find.byKey(const Key('rank_card')), findsOneWidget);
    expect(find.textContaining('Bu tur: 7/8'), findsOneWidget);
    expect(
      find.text('Günün ilk denemesi: sıralamaya bu giriyor.'),
      findsOneWidget,
    );
    expect(find.text('Deneyenler arasında 2. · 2 kişi'), findsOneWidget);
    // It counted for the day like any round.
    expect(store.practicedToday, isTrue);
    expect(store.todayXp, 7 * 10 + 2);
    expect(ranking.dailyFirst[id]!.correct, 7);
    expect(server.submits.single.$1, id);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a level round shows the best and the join button when not '
      'joined', (tester) async {
    await pump(
      tester,
      DailyChallengePage(day: store.now, tier: ChallengeTier.middle),
    );
    await playChallenge(tester, ChallengeTier.middle);
    expect(find.byKey(const Key('rank_best')), findsOneWidget);
    expect(find.byKey(const Key('rank_join')), findsOneWidget);
    expect(server.submits, isEmpty);
  });

  testWidgets('signed out: the device best only, no board', (tester) async {
    allowed = false;
    await pump(
      tester,
      DailyChallengePage(day: store.now, tier: ChallengeTier.beginner),
    );
    await playChallenge(tester, ChallengeTier.beginner);
    expect(find.byKey(const Key('rank_best')), findsOneWidget);
    expect(find.byKey(const Key('rank_standing')), findsNothing);
    expect(find.textContaining('hesabınla giriş yap'), findsOneWidget);
  });

  testWidgets('the tile shows today\'s result once played', (tester) async {
    await pump(
      tester,
      const Scaffold(body: Center(child: DailyChallengeTile())),
    );
    String line() => tester
        .widget<Text>(find.byKey(const Key('daily_challenge_line')))
        .data!;
    expect(line(), '8 soru');
    await tester.tap(find.byKey(const Key('daily_challenge_card')));
    await tester.pumpAndSettle();
    await playChallenge(tester, challengeTierOf(store));
    await tap(tester, 'listen_done');
    await tester.pumpAndSettle();
    expect(line(), startsWith('8/8'));
  });

  testWidgets('rankings screen: join, friend code, a friend, leave', (
    tester,
  ) async {
    await pump(tester, const RankingScreen());
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Paylaşılan: seçtiğin takma ad'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('rank_nickname')), 'Ada');
    await tap(tester, 'rank_join_submit');
    await tester.pumpAndSettle();
    expect(find.textContaining('ABCD2345'), findsOneWidget);
    expect(find.byKey(const Key('rank_week')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('rank_add_code')), 'nope');
    await tap(tester, 'rank_add_friend');
    await tester.pumpAndSettle();
    expect(find.text('Bu arkadaş kodu bulunamadı.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('rank_add_code')), 'frnd2345');
    await tap(tester, 'rank_add_friend');
    await tester.pumpAndSettle();
    expect(find.text('Bora arkadaşın oldu.'), findsOneWidget);
    await tap(tester, 'rank_leave');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rank_leave_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Sıralamadan ayrıldın.'), findsOneWidget);
    expect(ranking.joined, isFalse);
    expect(server.profile, isNull);
  });

  testWidgets('rankings screen signed out says why', (tester) async {
    allowed = false;
    await pump(tester, const RankingScreen());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rank_signed_out')), findsOneWidget);
    expect(find.byKey(const Key('rank_nickname')), findsNothing);
  });

  test('builds have the rankings server on unless turned off', () {
    expect(rankingsServerEnabled, isTrue);
  });

  testWidgets('without a rankings backend (no server, or turned off) the '
      'card shows the device best only, never a join button', (tester) async {
    ranking = RankingController(
      persistence: MemoryRankingPersistence(),
      canUseAccount: () => true,
    );
    await pump(
      tester,
      DailyChallengePage(day: store.now, tier: ChallengeTier.beginner),
    );
    await playChallenge(tester, ChallengeTier.beginner);
    expect(find.byKey(const Key('rank_best')), findsOneWidget);
    expect(find.byKey(const Key('rank_join')), findsNothing);
    expect(find.byKey(const Key('rank_standing')), findsNothing);
  });

  group('melody duel (DUEL-01)', () {
    late FakeDuelBackend duels;
    var sings = 0;

    /// Stands in for the echo screen: one take of [right]/[steps].
    DuelSinger singer(int right, int steps) =>
        (id, scored) => Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              key: const Key('fake_sing'),
              onPressed: () {
                sings++;
                scored(right, steps);
                Navigator.pop(ctx);
              },
              child: Text(id),
            ),
          ),
        );

    setUp(() async {
      sings = 0;
      duels = FakeDuelBackend(friendCodes: {'FRND2345': 'Bora'});
      server.friendList.add(
        const RankingFriend(nickname: 'Bora', friendCode: 'FRND2345'),
      );
      ranking.duels = duels;
      await ranking.join('Ada');
    });

    test('builds have the duel server on unless turned off', () {
      expect(duelServerEnabled, isTrue);
    });

    testWidgets('the rankings screen opens duels only with a duel server', (
      tester,
    ) async {
      await pump(tester, const RankingScreen());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rank_open_duel')), findsOneWidget);
      ranking.duels = null;
      await pump(tester, const RankingScreen());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rank_open_duel')), findsNothing);
    });

    testWidgets('sing and send: only the score goes, with the melody id', (
      tester,
    ) async {
      await pump(tester, DuelScreen(random: Random(1), singer: singer(5, 6)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('duel_privacy')), findsOneWidget);
      await tap(tester, 'duel_challenge_FRND2345');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fake_sing')));
      await tester.pumpAndSettle();
      expect(sings, 1);
      expect(duels.duels, hasLength(1));
      final d = duels.duels.single;
      expect(d.role, DuelRole.challenger);
      expect(d.mine!.right, 5);
      expect(duelMelody(d.melodyId), isNotNull);
      expect(d.contentVersion, echoContentVersion);
      expect(
        find.textContaining('Bora için düello gönderildi'),
        findsOneWidget,
      );
      expect(find.textContaining('Bora henüz söylemedi'), findsOneWidget);
    });

    testWidgets('no measured take: nothing is sent', (tester) async {
      await pump(
        tester,
        DuelScreen(
          singer: (id, scored) => Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                key: const Key('fake_sing'),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('x'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, 'duel_challenge_FRND2345');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fake_sing')));
      await tester.pumpAndSettle();
      expect(duels.duels, isEmpty);
      expect(find.textContaining('düello gönderilmedi'), findsOneWidget);
    });

    testWidgets('an incoming duel: see their score, sing, see who won', (
      tester,
    ) async {
      final d = duels.seedIncoming(
        'Bora',
        'l1-up',
        DuelScore(right: 2, steps: 3),
      );
      await pump(tester, DuelScreen(singer: singer(3, 3)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bora: 2/3 nota'), findsOneWidget);
      await tap(tester, 'duel_sing_${d.id}');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fake_sing')));
      await tester.pumpAndSettle();
      expect(duels.answers.single.$2.right, 3);
      expect(find.byKey(Key('duel_sing_${d.id}')), findsNothing);
      expect(find.text('Kazandın'), findsOneWidget);
      expect(find.text('Sen 3/3 · Bora 2/3'), findsOneWidget);
    });

    testWidgets('decline removes an incoming duel', (tester) async {
      final d = duels.seedIncoming(
        'Bora',
        'l1-up',
        DuelScore(right: 2, steps: 3),
      );
      await pump(tester, DuelScreen(singer: singer(3, 3)));
      await tester.pumpAndSettle();
      await tap(tester, 'duel_decline_${d.id}');
      await tester.pumpAndSettle();
      expect(duels.duels, isEmpty);
      expect(find.byKey(Key('duel_turn_${d.id}')), findsNothing);
    });

    testWidgets('a melody this version lacks cannot be sung', (tester) async {
      final d = duels.seedIncoming(
        'Bora',
        'l99-future',
        DuelScore(right: 2, steps: 3),
      );
      await pump(tester, DuelScreen(singer: singer(3, 3)));
      await tester.pumpAndSettle();
      expect(find.textContaining('bu sürümünde yok'), findsOneWidget);
      final button = tester.widget<BigButton>(
        find.byKey(Key('duel_sing_${d.id}')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('without the rankings joined, the duel screen says why', (
      tester,
    ) async {
      allowed = false;
      await pump(tester, const DuelScreen());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('duel_off')), findsOneWidget);
    });
  });
}
