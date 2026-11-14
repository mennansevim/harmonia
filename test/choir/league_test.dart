import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/league_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/league.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'support/fake_choir_backend.dart';
import 'support/fake_choir_remote.dart';

final _t0 = DateTime.utc(2026, 11, 10, 18);
final _monday = DateTime.utc(2026, 11, 9);

ChoirMember _singer(String id, ChoirPart part) => ChoirMember(
  userId: id,
  choirId: 'c1',
  displayName: id,
  role: ChoirRole.singer,
  part: part,
  joinedAt: _t0,
);

PracticeWeek _week(String id, int days, [int? acc]) => PracticeWeek(
  choirId: 'c1',
  memberId: id,
  weekStart: _monday,
  days: days,
  accuracy: acc,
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
  group('rules', () {
    final members = [
      _singer('ayse', ChoirPart.soprano),
      _singer('ece', ChoirPart.soprano),
      _singer('aylin', ChoirPart.alto),
      _singer('deniz', ChoirPart.tenor),
      _singer('tolga', ChoirPart.tenor),
    ];
    final weeks = [
      _week('ayse', 5, 70),
      _week('ece', 5, 90),
      _week('aylin', 6),
      _week('deniz', 0),
      _week('tolga', 0),
      // Last week and a former member never count.
      PracticeWeek(
        choirId: 'c1',
        memberId: 'ayse',
        weekStart: DateTime.utc(2026, 11, 2),
        days: 7,
      ),
      _week('gone', 7),
    ];

    test('a week starts on Monday; evidence counts days with answers', () {
      expect(weekStartOf(DateTime(2026, 11, 15, 23)), _monday);
      expect(weekStartOf(DateTime(2026, 11, 9)), _monday);
      final e = weekEvidence(DateTime(2026, 11, 12), {
        DateTime(2026, 11, 9): (questions: 10, correct: 8),
        DateTime(2026, 11, 10): (questions: 0, correct: 0),
        DateTime(2026, 11, 11): (questions: 10, correct: 6),
        DateTime(2026, 11, 8): (questions: 50, correct: 50),
      });
      expect(e.days, 2);
      expect(e.accuracy, 70);
      expect(weekEvidence(DateTime(2026, 11, 12), const {}).accuracy, isNull);
      expect(() => _week('x', 8), throwsArgumentError);
      expect(
        () => PracticeWeek(
          choirId: 'c1',
          memberId: 'x',
          weekStart: DateTime.utc(2026, 11, 10),
          days: 1,
        ),
        throwsArgumentError,
      );
    });

    test('the part league ranks average days; the goal sums them', () {
      final league = partLeague(
        weeks: weeks,
        members: members,
        weekStart: _monday,
      );
      expect(
        [for (final p in league) p.part],
        [ChoirPart.alto, ChoirPart.soprano, ChoirPart.tenor],
      );
      expect(league[1].averageDays, 5.0);
      expect(league[1].reporters, 2);
      expect(choirDays(weeks: weeks, members: members, weekStart: _monday), 16);
    });

    test('week best: most days, accuracy breaks ties, never alone or idle', () {
      final best = weekBest(weeks: weeks, members: members, weekStart: _monday);
      expect(best.keys, [ChoirPart.soprano]);
      expect(best[ChoirPart.soprano]!.single.userId, 'ece');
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

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('league');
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
      ]) {
        final b = FakeChoirBackend(server, signedInAs: who);
        await sef.decideJoin(
          await b.requestJoin(code, who, part),
          approve: true,
        );
      }
    });
    tearDown(() => tmp.delete(recursive: true));

    test('off until the conductor switches it on; reciprocity holds', () async {
      final ayse = await storeFor('ayse');
      await ayse.reportWeek(choirId, days: 3);
      expect(work.weeks, isEmpty);
      await expectLater(
        ayse.setLeague(choirId, enabled: true, goalDays: 30),
        completes,
      );
      expect(work.leagues, isEmpty);

      final sef = await storeFor('sef');
      await sef.setLeague(choirId, enabled: true, goalDays: 30);
      await ayse.syncOnline(choirId);
      await ayse.reportWeek(choirId, days: 3, accuracy: 80);
      final ece = await storeFor('ece');
      expect(ece.visibleWeeks(choirId), isEmpty);
      await ece.reportWeek(choirId, days: 5);
      expect(ece.visibleWeeks(choirId), hasLength(2));
      await sef.syncOnline(choirId);
      expect(sef.visibleWeeks(choirId), hasLength(2));

      await ece.leaveLeague(choirId);
      expect(work.weeks.single.memberId, 'ayse');
    });

    test('the server refuses a week from the past', () async {
      final sef = await storeFor('sef');
      await sef.setLeague(choirId, enabled: true, goalDays: 30);
      final remote = FakeChoirRemote(
        work,
        FakeChoirBackend(server, signedInAs: 'ayse'),
      );
      await expectLater(
        remote.reportWeek(
          PracticeWeek(
            choirId: choirId,
            memberId: 'ayse',
            weekStart: DateTime.utc(2026, 10, 12),
            days: 3,
          ),
        ),
        throwsA(isA<ChoirBackendException>()),
      );
    });
  });

  group('screen', () {
    late Directory tmp;
    late ChoirStore store;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('league_ui');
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
        home: home,
      ),
    );

    testWidgets('off: says so; on: the singer shares the week', (tester) async {
      await tester.pumpWidget(
        app(
          LeagueScreen(choirId: 'c1', evidence: () => (days: 4, accuracy: 75)),
        ),
      );
      expect(find.byKey(const Key('league_off')), findsOneWidget);
      expect(find.byKey(const Key('league_switch')), findsNothing);

      store.leagues['c1'] = ChoirLeague(
        choirId: 'c1',
        enabled: true,
        goalDays: 20,
      );
      store.weeks.add(_week('ece', 6));
      await tester.pumpWidget(
        app(
          LeagueScreen(choirId: 'c1', evidence: () => (days: 4, accuracy: 75)),
        ),
      );
      await tester.pump();
      expect(
        find.text('Bu hafta 4 gün çalıştın · ilk deneme doğruluğu 75/100'),
        findsOneWidget,
      );
      // Not yet shared: the other singer's week is hidden.
      expect(find.byKey(const Key('league_part_soprano')), findsNothing);
      await tester.tap(find.byKey(const Key('league_share_week')));
      await tester.pumpAndSettle();
      expect(store.myWeek('c1', _monday)!.days, 4);
      expect(find.byKey(const Key('league_part_soprano')), findsOneWidget);
      // The hero goal card is taller (Figma 93): scroll to the part rows.
      await tester.scrollUntilVisible(
        find.byKey(const Key('league_part_alto')),
        120,
      );
      expect(find.byKey(const Key('league_part_alto')), findsOneWidget);
      expect(find.text('10 / 20 gün'), findsOneWidget);
    });
  });
}
