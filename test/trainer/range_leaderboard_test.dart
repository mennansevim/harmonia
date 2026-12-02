import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/badges.dart';
import 'package:resonia/trainer/domain/range_leaderboard.dart';
import 'package:resonia/trainer/koro/range_leaderboard_view.dart';
import 'package:resonia/trainer/koro/range_score.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/stats/badge_shelf.dart';
import 'package:resonia/trainer/ui/kit.dart';

RangeEntry<String> _e(String id, int low, int high, int score) =>
    RangeEntry(id: id, lowMidi: low, highMidi: high, matchScore: score);

void main() {
  group('board', () {
    test('ranks by match score only; ties share the better place', () {
      final board = RangeLeaderboard.of([
        _e('wide', 40, 80, 50),
        _e('a', 55, 70, 90),
        _e('b', 56, 71, 90),
        _e('c', 57, 72, 70),
      ]);
      expect([for (final r in board.rows) r.entry.id], ['a', 'b', 'c', 'wide']);
      expect([for (final r in board.rows) r.rank], [1, 1, 3, 4]);
      expect(
        [for (final r in board.rows) r.place],
        [RangePlace.gold, RangePlace.gold, RangePlace.bronze, null],
      );
      // The widest range wins both note medals, never a podium place.
      expect(board.medalsOf('wide'), [
        RangeMedal.highestNote,
        RangeMedal.lowestNote,
      ]);
    });

    test('no podium under three entries, no medal under two', () {
      final one = RangeLeaderboard.of([_e('me', 50, 70, 80)]);
      expect(one.rows.single.place, isNull);
      expect(one.medals, isEmpty);
      final two = RangeLeaderboard.of([
        _e('me', 50, 70, 80),
        _e('you', 52, 72, 60),
      ]);
      expect([for (final r in two.rows) r.place], [null, null]);
      expect(two.medals[RangeMedal.highestNote], ['you']);
      expect(two.medals[RangeMedal.lowestNote], ['me']);
      expect(rangePodiumMinimum, 3);
      expect(rangeMedalMinimum, 2);
    });

    test('equal top or bottom notes share the medal', () {
      final board = RangeLeaderboard.of([
        _e('a', 50, 72, 80),
        _e('b', 50, 72, 60),
        _e('c', 55, 70, 70),
      ]);
      expect(board.medals[RangeMedal.highestNote], ['a', 'b']);
      expect(board.medals[RangeMedal.lowestNote], ['a', 'b']);
      expect(board.medalsOf('c'), isEmpty);
    });

    test('a range needs two notes and a 0–100 score', () {
      expect(() => _e('x', 60, 60, 50), throwsArgumentError);
      expect(() => _e('x', 60, 55, 50), throwsArgumentError);
      expect(() => _e('x', 55, 60, 101), throwsArgumentError);
      expect(() => _e('x', 55, 60, -1), throwsArgumentError);
    });
  });

  group('device history', () {
    test('a test with its notes enters the board; points alone do not', () {
      final store = TrainerStore(MemoryTrainerPersistence());
      store.addRangeScore(70);
      expect(store.rangeScores, [70]);
      expect(store.rangeTests, isEmpty);
      store.addRangeScore(80, lowMidi: 53, highMidi: 69);
      expect(store.rangeTests.single.highMidi, 69);
      expect(store.rangeTests.single.points, 80);
      // An inverted pair is not a range.
      store.addRangeScore(80, lowMidi: 69, highMidi: 53);
      expect(store.rangeTests, hasLength(1));
    });

    test('kept across a reload, capped, dropped on another formula', () async {
      final p = MemoryTrainerPersistence();
      final store = TrainerStore(p);
      await store.load();
      for (var i = 0; i < TrainerStore.maxRangeScores + 3; i++) {
        store.addRangeScore(i, lowMidi: 50, highMidi: 60 + i % 10);
      }
      store
        ..recordRangeAward(place: 2, noteMedal: true)
        ..save();
      await store.flush();
      expect(store.rangeTests, hasLength(TrainerStore.maxRangeScores));
      final again = TrainerStore(p);
      await again.load();
      expect(again.rangeTests, hasLength(TrainerStore.maxRangeScores));
      expect(again.rangeTests.last.points, store.rangeTests.last.points);
      expect(again.rangeBestPlace, 2);
      expect(again.rangeNoteMedal, isTrue);

      final other = TrainerStore(
        MemoryTrainerPersistence({
          'rangeScoreModel': 'width-weighted',
          'rangeTests': [
            {'low': 50, 'high': 60, 'points': 70, 'day': '2026-11-01'},
          ],
        }),
      );
      await other.load();
      expect(other.rangeTests, isEmpty);

      final broken = TrainerStore(
        MemoryTrainerPersistence({
          'rangeScoreModel': rangeScoreModelVersion,
          'rangeTests': [
            {'low': 60, 'high': 50, 'points': 70, 'day': '2026-11-01'},
            {'low': 50, 'high': 60, 'points': 170, 'day': '2026-11-01'},
            {'low': 50, 'high': 60, 'day': '2026-11-01'},
            'junk',
            {'low': 50, 'high': 62, 'points': 70, 'day': '2026-11-01'},
          ],
          'rangeBestPlace': 7,
        }),
      );
      await broken.load();
      expect(broken.rangeTests.single.highMidi, 62);
      expect(broken.rangeBestPlace, isNull);
    });

    test('an award keeps the best place and never goes back', () {
      final store = TrainerStore(MemoryTrainerPersistence());
      expect(store.recordRangeAward(place: 3), isTrue);
      expect(store.recordRangeAward(place: 3), isFalse);
      expect(store.recordRangeAward(place: 1), isTrue);
      expect(store.recordRangeAward(place: 2), isFalse);
      expect(store.recordRangeAward(place: 4), isFalse);
      expect(store.rangeBestPlace, 1);
      expect(store.recordRangeAward(noteMedal: true), isTrue);
      expect(store.recordRangeAward(noteMedal: true), isFalse);
    });

    test('the choir awards earn their badges; the device board does not', () {
      final store = TrainerStore(MemoryTrainerPersistence());
      for (var i = 0; i < 5; i++) {
        store.addRangeScore(60 + i, lowMidi: 50 - i, highMidi: 70 + i);
      }
      bool earned(PracticeBadge b) => practiceBadges(
        badgeEvidenceOf(store),
      ).firstWhere((s) => s.badge == b).earned;
      expect(earned(PracticeBadge.rangePodium), isFalse);
      expect(earned(PracticeBadge.rangeNoteMedal), isFalse);
      store.recordRangeAward(place: 3, noteMedal: true);
      expect(earned(PracticeBadge.rangePodium), isTrue);
      expect(earned(PracticeBadge.rangeNoteMedal), isTrue);
      expect(badgeTitle(PracticeBadge.rangePodium), isNotEmpty);
    });
  });

  group('views', () {
    Future<TrainerStore> pump(
      WidgetTester tester,
      Widget child, {
      List<(int, int, int)> tests = const [],
    }) async {
      final store = TrainerStore(
        MemoryTrainerPersistence({'onboardingDone': true}),
        clock: () => DateTime(2026, 11, 24, 9),
      );
      await store.load();
      for (final (low, high, points) in tests) {
        store.addRangeScore(points, lowMidi: low, highMidi: high);
      }
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TrainerScope(
          store: store,
          audio: TrainerAudio.silent(),
          liveAudio: false,
          child: MaterialApp(
            theme: trainerTheme(),
            home: Scaffold(body: ListView(children: [child])),
          ),
        ),
      );
      await tester.pump();
      return store;
    }

    testWidgets('hidden unless this run was saved', (tester) async {
      await pump(
        tester,
        const RangeLeaderboardCard(savedThisRun: false),
        tests: [(50, 70, 80)],
      );
      expect(find.byKey(const Key('range_leaderboard_card')), findsNothing);
    });

    testWidgets('a first test is saved, with no place or medal yet', (
      tester,
    ) async {
      await pump(
        tester,
        const RangeLeaderboardCard(savedThisRun: true),
        tests: [(50, 70, 80)],
      );
      expect(find.byKey(const Key('range_leaderboard_card')), findsOneWidget);
      expect(find.textContaining('İlk testin kaydedildi'), findsOneWidget);
      final medal = tester.widget<RangeRankMedal>(find.byType(RangeRankMedal));
      expect(medal.place, isNull);
      expect(find.byType(RangeMedalChip), findsNothing);
    });

    testWidgets('this test on the podium with its note records', (
      tester,
    ) async {
      await pump(
        tester,
        const RangeLeaderboardCard(savedThisRun: true),
        // The newest (this) test: second best score, highest top note.
        tests: [(52, 68, 90), (50, 66, 60), (54, 70, 40), (53, 71, 75)],
      );
      // Top three only: this test is already among them.
      expect(find.byType(RangeRankMedal), findsNWidgets(3));
      expect(find.byKey(const Key('range_leader_row_2')), findsNothing);
      final mine = tester.widget<RangeRankMedal>(
        find.descendant(
          of: find.byKey(const Key('range_leader_row_3')),
          matching: find.byType(RangeRankMedal),
        ),
      );
      expect(mine.place, RangePlace.silver);
      expect(find.textContaining('Bu test'), findsOneWidget);
      final headline = tester
          .widget<Text>(find.byKey(const Key('range_leader_headline')))
          .data!;
      expect(headline, contains('Gümüş'));
      expect(headline, contains('en tiz rekorun'));
      expect(
        find.descendant(
          of: find.byKey(const Key('range_leader_row_3')),
          matching: find.byType(RangeMedalChip),
        ),
        findsOneWidget,
      );
    });

    testWidgets('this test off the podium is still shown with its place', (
      tester,
    ) async {
      await pump(
        tester,
        const RangeLeaderboardCard(savedThisRun: true),
        tests: [(52, 68, 90), (50, 66, 80), (53, 69, 75), (54, 72, 40)],
      );
      expect(find.byKey(const Key('range_leader_row_3')), findsOneWidget);
      expect(find.textContaining('Bu test'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('range_leader_headline')))
            .data,
        contains('4 testin arasında 4. sırada'),
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('range_leader_headline')))
            .data,
        contains('en tiz rekorun'),
      );
      await tester.tap(find.byKey(const Key('range_leaderboard_open')));
      await tester.pumpAndSettle();
      expect(find.byType(RangeLeaderboardScreen), findsOneWidget);
      expect(find.textContaining('Son test'), findsOneWidget);
      expect(
        find.byKey(const Key('range_leader_medal_highestNote')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('range_leader_medal_lowestNote')),
        findsOneWidget,
      );
    });

    testWidgets('the board says how to start when empty', (tester) async {
      await pump(
        tester,
        const SizedBox(height: 1400, child: RangeLeaderboardScreen()),
      );
      expect(find.byKey(const Key('range_leader_empty')), findsOneWidget);
      // No real board: three labelled samples, never ranked with the learner.
      expect(find.byKey(const Key('range_podium_sample')), findsOneWidget);
      expect(find.byKey(const Key('range_podium_sample_tag')), findsOneWidget);
      expect(find.byKey(const Key('range_podium')), findsNothing);
      for (final n in ['Elif', 'Deniz', 'Mert']) {
        expect(find.text(n), findsOneWidget);
      }
      expect(find.byKey(const Key('range_podium_me')), findsNothing);
      expect(find.byKey(const Key('range_podium_banner')), findsNothing);
      // Silver left, gold centre, bronze right; gold is the tallest bar.
      double x(String k) =>
          tester.getCenter(find.byKey(Key('range_podium_$k'))).dx;
      expect(x('silver'), lessThan(x('gold')));
      expect(x('gold'), lessThan(x('bronze')));
    });
  });
}
