import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/range_board_screen.dart';
import 'package:resonia/choir/app/range_share_card.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/choir_access.dart';
import 'package:resonia/choir/domain/range_result.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/range_leaderboard.dart';
import 'package:resonia/trainer/koro/range_leaderboard_view.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'support/fake_choir_backend.dart';
import 'support/fake_choir_remote.dart';

const _model = 'match-1';
final _t0 = DateTime.utc(2026, 11, 10, 18);

ChoirMember _singer(String id, ChoirPart part, {String choir = 'c1'}) =>
    ChoirMember(
      userId: id,
      choirId: choir,
      displayName: id,
      role: ChoirRole.singer,
      part: part,
      joinedAt: _t0,
    );

SharedRange _range(
  String id,
  int low,
  int high,
  int score, {
  String model = _model,
  String choir = 'c1',
}) => SharedRange(
  choirId: choir,
  memberId: id,
  lowMidi: low,
  highMidi: high,
  matchScore: score,
  modelVersion: model,
  measuredAt: _t0,
);

class _Files implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async => true;
  @override
  Future<bool> open(String path) async => true;
}

void main() {
  group('domain', () {
    final members = [
      _singer('ayse', ChoirPart.soprano),
      _singer('ece', ChoirPart.soprano),
      _singer('aylin', ChoirPart.alto),
      _singer('bora', ChoirPart.bass),
      ChoirMember(
        userId: 'sef',
        choirId: 'c1',
        displayName: 'Şef',
        role: ChoirRole.conductor,
        joinedAt: _t0,
      ),
    ];
    final results = [
      _range('ayse', 60, 81, 70),
      _range('ece', 62, 79, 88),
      _range('aylin', 53, 74, 70),
      _range('bora', 40, 64, 55),
      // Another score formula and a conductor never rank.
      _range('sef', 50, 70, 99),
      _range('ayse', 60, 90, 99, model: 'old-0', choir: 'c2'),
    ];

    test('the default order is the match score; ties share a place', () {
      final board = rangeBoard(
        results: results,
        members: members,
        modelVersion: _model,
      );
      expect(
        [for (final s in board) s.member.userId],
        ['ece', 'aylin', 'ayse', 'bora'],
      );
      expect([for (final s in board) s.rank], [1, 2, 2, 4]);
    });

    test('width, top and bottom notes are other orders, by part too', () {
      List<String> order(RangeSort sort, {ChoirPart? part}) => [
        for (final s in rangeBoard(
          results: results,
          members: members,
          modelVersion: _model,
          sort: sort,
          part: part,
        ))
          s.member.userId,
      ];
      expect(order(RangeSort.width), ['bora', 'aylin', 'ayse', 'ece']);
      expect(order(RangeSort.highest), ['ayse', 'ece', 'aylin', 'bora']);
      expect(order(RangeSort.lowest), ['bora', 'aylin', 'ayse', 'ece']);
      expect(order(RangeSort.match, part: ChoirPart.soprano), ['ece', 'ayse']);
    });

    test('a badge needs two singers of the part; high and low by part', () {
      final badges = rangeBadges(
        results: results,
        members: members,
        modelVersion: _model,
      );
      expect(badges.keys, [ChoirPart.soprano]);
      final soprano = badges[ChoirPart.soprano]!;
      expect(soprano[RangeBadge.cleanest]!.single.userId, 'ece');
      expect(soprano[RangeBadge.widest]!.single.userId, 'ayse');
      expect(soprano[RangeBadge.highest]!.single.userId, 'ayse');
      expect(soprano.containsKey(RangeBadge.lowest), isFalse);
    });

    test('RANGE-LEADER: podium by match score, choir-wide note medals', () {
      final leaders = rangeLeaderboardOf(
        rangeBoard(results: results, members: members, modelVersion: _model),
      );
      RangePlace? place(String id) => leaders.rowOf(id)?.place;
      expect(place('ece'), RangePlace.gold);
      // A tie shares the better place: two silvers, then rank 4 off the
      // podium (no bronze).
      expect(place('aylin'), RangePlace.silver);
      expect(place('ayse'), RangePlace.silver);
      expect(leaders.rowOf('bora')!.rank, 4);
      expect(place('bora'), isNull);
      // The conductor's 99 and the old formula never rank or win a medal.
      expect(leaders.rowOf('sef'), isNull);
      expect(leaders.medals[RangeMedal.highestNote], ['ayse']);
      expect(leaders.medals[RangeMedal.lowestNote], ['bora']);
      // Width and notes never hand out the podium: bora has the widest and
      // lowest range but the lowest match score.
      expect(leaders.medalsOf('bora'), [RangeMedal.lowestNote]);
    });

    test('a result outside the sung range or with a bad score is refused', () {
      expect(() => _range('a', 70, 60, 50), throwsArgumentError);
      expect(() => _range('a', 10, 60, 50), throwsArgumentError);
      expect(() => _range('a', 60, 70, 101), throwsArgumentError);
      final back = SharedRange.fromJson(_range('a', 60, 72, 80).toJson());
      expect(back.semitones, 12);
      expect(back.measuredAt, _t0);
    });

    test('access: singers share; others are seen only after sharing', () {
      final access = ChoirAccess(members);
      final conductor = members.last;
      final ayse = members.first;
      final ece = members[1];
      expect(access.canShareRange('c1', ayse), isTrue);
      expect(access.canShareRange('c1', conductor), isFalse);
      final r = _range('ece', 62, 79, 88);
      expect(access.canSeeRange(conductor, r, viewerShared: false), isTrue);
      expect(access.canSeeRange(ece, r, viewerShared: false), isTrue);
      expect(access.canSeeRange(ayse, r, viewerShared: false), isFalse);
      expect(access.canSeeRange(ayse, r, viewerShared: true), isTrue);
      final outsider = _singer('x', ChoirPart.alto, choir: 'c9');
      expect(access.canSeeRange(outsider, r, viewerShared: true), isFalse);
    });
  });

  group('online, through the fake server', () {
    late Directory tmp;
    late FakeChoirServer server;
    late FakeWorkServer work;
    late String choirId;

    Future<ChoirStore> storeFor(String user) async {
      final root = await Directory('${tmp.path}/$user').create(recursive: true);
      final store =
          ChoirStore(
              persistence: MemoryChoirPersistence(),
              mediaRoot: () async => root,
              clock: () => server.now,
            )
            ..remote = FakeChoirRemote(
              work,
              FakeChoirBackend(server, signedInAs: user),
            );
      await store.load();
      await store.syncOnline(choirId);
      return store;
    }

    Future<void> share(ChoirStore s, int low, int high, int score) =>
        s.shareRange(
          choirId,
          lowMidi: low,
          highMidi: high,
          matchScore: score,
          modelVersion: _model,
          measuredAt: server.now,
        );

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('range_board');
      server = FakeChoirServer();
      work = FakeWorkServer(
        server,
        await Directory('${tmp.path}/drive').create(),
      );
      final sef = FakeChoirBackend(server, signedInAs: 'sef');
      choirId = await sef.createChoir('Koro', 'Şef');
      final code = await sef.createInvite(choirId);
      for (final (who, part) in [
        ('ayse', ChoirPart.soprano),
        ('ece', ChoirPart.soprano),
        ('aylin', ChoirPart.alto),
      ]) {
        final b = FakeChoirBackend(server, signedInAs: who);
        await sef.decideJoin(
          await b.requestJoin(code, who, part),
          approve: true,
        );
      }
    });
    tearDown(() => tmp.delete(recursive: true));

    test('reciprocity: a singer sees the board only after sharing', () async {
      final ayse = await storeFor('ayse');
      final ece = await storeFor('ece');
      await share(ayse, 60, 81, 70);
      await ece.syncOnline(choirId);
      expect(ece.rangeBoardOf(choirId, modelVersion: _model), isEmpty);
      await share(ece, 62, 79, 88);
      final board = ece.rangeBoardOf(choirId, modelVersion: _model);
      expect([for (final s in board) s.member.displayName], ['ece', 'ayse']);
      final sef = await storeFor('sef');
      expect(sef.rangeBoardOf(choirId, modelVersion: _model), hasLength(2));
    });

    test('the conductor cannot share; a second share in a day is refused', () {
      return () async {
        final sef = await storeFor('sef');
        await share(sef, 48, 70, 80);
        expect(work.ranges, isEmpty);
        final ayse = await storeFor('ayse');
        await share(ayse, 60, 81, 70);
        await expectLater(
          share(ayse, 60, 83, 75),
          throwsA(isA<ChoirBackendException>()),
        );
        server.now = server.now.add(const Duration(hours: 21));
        await share(ayse, 60, 83, 75);
        expect(work.ranges.single.highMidi, 83);
      }();
    });

    test('unsharing takes the result off the board', () async {
      final ayse = await storeFor('ayse');
      await share(ayse, 60, 81, 70);
      expect(ayse.myRange(choirId), isNotNull);
      await ayse.unshareRange(choirId);
      expect(ayse.myRange(choirId), isNull);
      expect(work.ranges, isEmpty);
    });
  });

  group('screens', () {
    late Directory tmp;
    late ChoirStore store;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('range_ui');
      store = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => tmp,
        clock: () => _t0,
      );
      await store.load();
      store.choirs.add(
        Choir(id: 'c1', name: 'Oda Korosu', conductorId: 'sef', createdAt: _t0),
      );
      store.members.addAll([
        _singer(store.myId, ChoirPart.alto),
        _singer('ece', ChoirPart.soprano),
      ]);
    });
    tearDown(() => tmp.delete(recursive: true));

    Widget app(Widget home) => ChoirScope(
      store: store,
      bundles: ChoirBundles(store, () async => tmp),
      files: _Files(),
      newPlayer: () => throw UnimplementedError(),
      newCapture: () => throw UnimplementedError(),
      workDirectory: () async => tmp,
      child: MaterialApp(
        theme: trainerTheme(),
        locale: const Locale('tr'),
        supportedLocales: const [Locale('en'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: home),
      ),
    );

    testWidgets('the share card sends nothing until tapped, then places me', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          ListView(
            children: [
              RangeShareCard(
                lowMidi: 53,
                highMidi: 74,
                matchScore: 70,
                modelVersion: _model,
                measuredAt: _t0,
              ),
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('range_share_card')), findsOneWidget);
      expect(store.ranges, isEmpty);
      await tester.tap(find.byKey(const Key('range_share_c1')));
      await tester.pumpAndSettle();
      expect(store.myRange('c1')!.matchScore, 70);
      expect(find.text('Partinde 1. / 1 · koroda 1. / 1'), findsOneWidget);
    });

    testWidgets('RANGE-LEADER: sharing shows my place and keeps the award', (
      tester,
    ) async {
      store.members.addAll([
        _singer('ayse', ChoirPart.soprano),
        _singer('bora', ChoirPart.bass),
      ]);
      store.ranges.addAll([
        _range('ece', 62, 79, 60),
        _range('ayse', 60, 81, 50),
        _range('bora', 45, 64, 40),
      ]);
      final trainer = TrainerStore(MemoryTrainerPersistence());
      await trainer.load();
      await tester.pumpWidget(
        TrainerScope(
          store: trainer,
          audio: TrainerAudio.silent(),
          liveAudio: false,
          child: app(
            ListView(
              children: [
                RangeShareCard(
                  lowMidi: 40,
                  highMidi: 74,
                  matchScore: 70,
                  modelVersion: _model,
                  measuredAt: _t0,
                ),
              ],
            ),
          ),
        ),
      );
      // Nothing is kept before the share.
      expect(trainer.rangeBestPlace, isNull);
      await tester.tap(find.byKey(const Key('range_share_c1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('range_awards_c1')), findsOneWidget);
      expect(find.text('Altın · 1.'), findsOneWidget);
      expect(find.byType(RangeMedalChip), findsOneWidget);
      expect(trainer.rangeBestPlace, 1);
      expect(trainer.rangeNoteMedal, isTrue);
    });

    testWidgets('RANGE-LEADER: podium medals, choir medals and the badge', (
      tester,
    ) async {
      store.members.addAll([
        _singer('ayse', ChoirPart.soprano),
        _singer('bora', ChoirPart.bass),
      ]);
      store.ranges.addAll([
        _range('ece', 62, 79, 88),
        _range('ayse', 60, 84, 61),
        _range('bora', 40, 64, 55),
        _range(store.myId, 53, 74, 70),
      ]);
      final trainer = TrainerStore(MemoryTrainerPersistence());
      await trainer.load();
      // Tall enough for the whole board, medals included.
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TrainerScope(
          store: trainer,
          audio: TrainerAudio.silent(),
          liveAudio: false,
          child: app(const RangeBoardScreen(choirId: 'c1')),
        ),
      );
      await tester.pump();
      await tester.pump();
      // ece 88 gold, me 70 silver, ayse 61 bronze, bora 55 off the podium.
      RangePlace? place(String id) => tester
          .widgetList<RangeRankMedal>(
            find.descendant(
              of: find.byKey(Key('range_row_$id')),
              matching: find.byType(RangeRankMedal),
            ),
          )
          .firstOrNull
          ?.place;
      expect(place('ece'), RangePlace.gold);
      expect(place(store.myId), RangePlace.silver);
      expect(place('ayse'), RangePlace.bronze);
      expect(place('bora'), isNull);
      // The podium bars carry the real names (never the sample).
      expect(find.byKey(const Key('range_podium')), findsOneWidget);
      expect(find.byKey(const Key('range_podium_sample')), findsNothing);
      Finder onPodium(String text) => find.descendant(
        of: find.byKey(const Key('range_podium')),
        matching: find.text(text),
      );
      expect(onPodium('ece'), findsOneWidget);
      expect(onPodium(store.myId), findsOneWidget);
      expect(onPodium('SEN'), findsOneWidget);
      expect(onPodium('ayse'), findsOneWidget);
      expect(onPodium('bora'), findsNothing);
      // My place on the banner: a rank on the visible board, no percentile.
      expect(onPodium('#2'), findsOneWidget);
      expect(
        find.textContaining('4 kişi arasında 2. sıradasın'),
        findsOneWidget,
      );
      expect(find.textContaining('%'), findsNothing);
      expect(find.byKey(const Key('range_medal_highestNote')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('range_medal_lowestNote')),
          matching: find.text('bora'),
        ),
        findsOneWidget,
      );
      // Opening the board kept my silver as badge evidence.
      expect(trainer.rangeBestPlace, 2);
      expect(trainer.rangeNoteMedal, isFalse);
      // Another order never shows podium medals.
      await tester.tap(find.byKey(const Key('range_sort_width')));
      await tester.pump();
      expect(find.byType(RangeRankMedal), findsNothing);
    });

    testWidgets('the board asks a singer to share first, then lists', (
      tester,
    ) async {
      store.ranges.add(_range('ece', 62, 79, 88));
      await tester.pumpWidget(app(const RangeBoardScreen(choirId: 'c1')));
      await tester.pump();
      expect(find.byKey(const Key('range_share_first')), findsOneWidget);
      expect(find.byKey(const Key('range_row_ece')), findsNothing);
      expect(find.textContaining('Taslak ölçüm'), findsOneWidget);

      store.ranges.add(_range(store.myId, 53, 74, 70));
      await tester.pumpWidget(app(const RangeBoardScreen(choirId: 'c1')));
      await tester.pump();
      expect(find.byKey(const Key('range_row_ece')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('range_row_ece')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('range_row_ece')),
          matching: find.text('ece'),
        ),
        findsOneWidget,
      );
      // Two singers: note medals yes, podium places not yet (RANGE-LEADER).
      expect(find.byKey(const Key('range_medal_highestNote')), findsOneWidget);
      expect(find.byKey(const Key('range_place_ece')), findsNothing);
      String value(String id) =>
          tester.widget<Text>(find.byKey(Key('range_value_$id'))).data!;
      // The right side shows the value the board is sorted by.
      expect(value('ece'), '88');
      // Width order puts the wider alto range first.
      await tester.tap(find.byKey(const Key('range_sort_width')));
      await tester.pump();
      expect(value('ece'), '17');
      expect(value(store.myId), '21');
      expect(find.textContaining('Eşleşme 88'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(Key('range_row_${store.myId}')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.byKey(Key('range_row_${store.myId}'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('range_row_ece'))).dy),
      );
      await tester.tap(find.byKey(const Key('range_part_soprano')));
      await tester.pump();
      expect(find.byKey(Key('range_row_${store.myId}')), findsNothing);
    });
  });
}
