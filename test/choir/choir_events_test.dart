import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/events_screen.dart';
import 'package:resonia/choir/app/practice_screen.dart';
import 'package:resonia/choir/audio/take_engine.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/choir_access.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/domain/part_ladder.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'support/fake_choir_backend.dart';
import 'support/fake_choir_remote.dart';

class _Player implements ChoirPlayer {
  @override
  Stream<Duration> get positions => const Stream.empty();
  @override
  Stream<bool> get playingChanges => const Stream.empty();
  @override
  Future<Duration?> open(String path, {bool loop = false}) async =>
      const Duration(seconds: 30);
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> seek(Duration to) async {}
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> close() async {}
}

class _Capture implements TakeCapture {
  @override
  Stream<TakeInterruption> get interruptions => const Stream.empty();
  @override
  Stream<double> get levelsDb => const Stream.empty();
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<AudioRouteSnapshot> route() async => const AudioRouteSnapshot(
    input: AudioRouteKind.builtIn,
    output: AudioRouteKind.wired,
  );
  @override
  Future<int> start({
    required String vocalPath,
    String? accompanimentPath,
  }) async => 0;
  @override
  Future<void> stop() async {}
  @override
  Future<void> cancel() async {}
  @override
  Future<void> close() async {}
}

class _Files implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async => true;
  @override
  Future<bool> open(String path) async => true;
}

void main() {
  late Directory tmp;
  late FakeChoirServer server;
  late FakeWorkServer work;
  late String choirId;

  // The fake server's clock; stores read the same one.
  DateTime now() => server.now;

  Future<ChoirStore> storeFor(String user) async {
    final root = await Directory('${tmp.path}/$user').create(recursive: true);
    final store =
        ChoirStore(
            persistence: MemoryChoirPersistence(),
            mediaRoot: () async => root,
            clock: now,
          )
          ..remote = FakeChoirRemote(
            work,
            FakeChoirBackend(server, signedInAs: user),
          );
    await store.load();
    await store.syncOnline(choirId);
    return store;
  }

  ChoirEvent rehearsal(
    ChoirStore store, {
    Duration inDays = const Duration(days: 3),
  }) => ChoirEvent(
    id: store.newHex(),
    choirId: choirId,
    kind: EventKind.rehearsal,
    title: 'Salı provası',
    startsAt: now().add(inDays),
    createdAt: now(),
    place: 'Büyük salon',
  );

  Future<Assignment> publishWork(ChoirStore sef) async {
    server.drives[choirId] = 'koro@gmail.com';
    final f = File('${tmp.path}/gloria.mid');
    await f.writeAsBytes([77, 84, 104, 100]);
    final midi = await sef.addMidi(
      choir: sef.choir(choirId)!,
      sourcePath: f.path,
      fileName: 'gloria.mid',
      rights: RightsDeclaration.ownRecording,
      trackParts: const {1: ChoirPart.soprano, 2: ChoirPart.alto},
    );
    final a = Assignment(
      id: sef.newHex(),
      choirId: choirId,
      title: 'Gloria 1–24',
      parts: const [ChoirPart.soprano, ChoirPart.alto],
      pieces: [
        AssignmentPiece(
          id: 'p1',
          title: 'Gloria',
          mode: PieceMode.lyrics,
          midiReferenceId: midi.id,
          withAccompaniment: true,
        ),
      ],
      createdAt: now(),
    );
    await sef.publish(a);
    return a;
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('choir_events');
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
      await sef.decideJoin(await b.requestJoin(code, who, part), approve: true);
    }
  });
  tearDown(() => tmp.delete(recursive: true));

  group('domain', () {
    test('an event survives JSON and refuses an empty title', () {
      final e = ChoirEvent(
        id: 'e1',
        choirId: 'c1',
        kind: EventKind.concert,
        title: 'Yıl sonu konseri',
        startsAt: DateTime.utc(2026, 12, 20, 17),
        createdAt: DateTime.utc(2026, 11, 12),
        place: 'CRR',
        note: 'Siyah kıyafet',
      );
      final back = ChoirEvent.fromJson(e.toJson());
      expect(back.kind, EventKind.concert);
      expect(back.startsAt, e.startsAt);
      expect(back.place, 'CRR');
      expect(back.note, 'Siyah kıyafet');
      expect(
        () => ChoirEvent(
          id: 'e2',
          choirId: 'c1',
          kind: EventKind.rehearsal,
          title: '  ',
          startsAt: e.startsAt,
          createdAt: e.createdAt,
        ),
        throwsArgumentError,
      );
      expect(
        () => ChoirEvent.fromJson({...e.toJson(), 'startsAt': 'yarın'}),
        throwsFormatException,
      );
    });

    test('an event stays upcoming for a while after it starts', () {
      final e = ChoirEvent(
        id: 'e1',
        choirId: 'c1',
        kind: EventKind.rehearsal,
        title: 'Prova',
        startsAt: DateTime.utc(2026, 11, 12, 19),
        createdAt: DateTime.utc(2026, 11, 1),
      );
      expect(e.isUpcoming(DateTime.utc(2026, 11, 12, 20)), isTrue);
      expect(e.isUpcoming(DateTime.utc(2026, 11, 12, 23)), isFalse);
    });

    test('a ready mark made under another part does not count', () {
      ChoirMember singer(String id, ChoirPart part) => ChoirMember(
        userId: id,
        choirId: 'c1',
        displayName: id,
        role: ChoirRole.singer,
        part: part,
        joinedAt: DateTime.utc(2026, 11, 1),
      );
      ReadyMark mark(String id, ChoirPart part) => ReadyMark(
        choirId: 'c1',
        assignmentId: 'a1',
        pieceId: 'p1',
        memberId: id,
        part: part,
        markedAt: DateTime.utc(2026, 11, 2),
      );
      final members = [
        singer('ece', ChoirPart.soprano),
        // Moved from alto to soprano after marking.
        singer('moved', ChoirPart.soprano),
      ];
      final marks = [
        mark('ece', ChoirPart.soprano),
        mark('moved', ChoirPart.alto),
        // No longer in the choir.
        mark('gone', ChoirPart.soprano),
      ];
      expect(
        readyCount(
          assignmentId: 'a1',
          pieceId: 'p1',
          part: ChoirPart.soprano,
          members: members,
          marks: marks,
        ),
        1,
      );
    });
  });

  group('access', () {
    late ChoirMember sef, ece, aylin, stranger;
    late ChoirAccess access;
    setUp(() {
      ChoirMember m(
        String id,
        ChoirRole role, [
        ChoirPart? part,
        String c = 'c1',
      ]) => ChoirMember(
        userId: id,
        choirId: c,
        displayName: id,
        role: role,
        part: part,
        joinedAt: DateTime.utc(2026, 11, 1),
      );
      sef = m('sef', ChoirRole.conductor);
      ece = m('ece', ChoirRole.singer, ChoirPart.soprano);
      aylin = m('aylin', ChoirRole.singer, ChoirPart.alto);
      stranger = m('x', ChoirRole.conductor, null, 'c2');
      access = ChoirAccess([sef, ece, aylin, stranger]);
    });

    test('only the conductor of this choir writes the calendar', () {
      expect(access.canEditEvents('c1', sef), isTrue);
      expect(access.canEditEvents('c1', ece), isFalse);
      expect(access.canEditEvents('c1', stranger), isFalse);
    });

    test('an answer is read by its member and the conductor only', () {
      final r = EventRsvp(
        choirId: 'c1',
        eventId: 'e1',
        memberId: 'ece',
        answer: RsvpAnswer.notComing,
        updatedAt: DateTime.utc(2026, 11, 12),
        note: 'Sınavım var',
      );
      expect(access.canSeeRsvp(ece, r), isTrue);
      expect(access.canSeeRsvp(sef, r), isTrue);
      expect(access.canSeeRsvp(aylin, r), isFalse);
      expect(access.canSeeRsvp(stranger, r), isFalse);
    });

    test('only a singer with a part marks ready; the choir sees it', () {
      expect(access.canMarkReady('c1', ece), isTrue);
      expect(access.canMarkReady('c1', sef), isFalse);
      expect(access.canMarkReady('c1', stranger), isFalse);
      final mark = ReadyMark(
        choirId: 'c1',
        assignmentId: 'a1',
        pieceId: 'p1',
        memberId: 'ece',
        part: ChoirPart.soprano,
        markedAt: DateTime.utc(2026, 11, 12),
      );
      expect(access.canSeeReady(aylin, mark), isTrue);
      expect(access.canSeeReady(stranger, mark), isFalse);
    });
  });

  group('online calendar', () {
    test('the conductor adds an event; every singer sees it', () async {
      final sef = await storeFor('sef');
      final ece = await storeFor('ece');
      final event = rehearsal(sef);
      await sef.saveEvent(event);
      expect(ece.eventsOf(choirId), isEmpty);
      await ece.syncOnline(choirId);
      expect(ece.eventsOf(choirId).single.title, 'Salı provası');
      expect(ece.nextEvent()?.$2.id, event.id);
    });

    test('a singer cannot add or delete an event', () async {
      final sef = await storeFor('sef');
      final ece = await storeFor('ece');
      final event = rehearsal(sef);
      await expectLater(ece.saveEvent(rehearsal(ece)), throwsStateError);
      await sef.saveEvent(event);
      await ece.syncOnline(choirId);
      await expectLater(ece.removeEvent(event), throwsStateError);
      // The server refuses too, whatever the app thinks.
      await expectLater(
        ece.remote!.putEvent(rehearsal(ece)),
        throwsA(isA<ChoirBackendException>()),
      );
      await expectLater(
        ece.remote!.deleteEvent(event),
        throwsA(isA<ChoirBackendException>()),
      );
      expect(work.events.single.id, event.id);
    });

    test('an answer reaches the conductor and no other singer', () async {
      final sef = await storeFor('sef');
      final ece = await storeFor('ece');
      final aylin = await storeFor('aylin');
      final event = rehearsal(sef);
      await sef.saveEvent(event);
      await ece.syncOnline(choirId);
      await ece.answerEvent(event, RsvpAnswer.notComing, note: ' Sınavım var ');
      expect(ece.myRsvp(event)?.answer, RsvpAnswer.notComing);

      await sef.syncOnline(choirId);
      final seen = sef.rsvpsOf(event).single;
      expect(seen.memberId, 'ece');
      expect(seen.note, 'Sınavım var');

      await aylin.syncOnline(choirId);
      expect(aylin.rsvps, isEmpty);
      expect(aylin.rsvpsOf(event), isEmpty);
    });

    test('an answer can change and be taken back', () async {
      final sef = await storeFor('sef');
      final ece = await storeFor('ece');
      final event = rehearsal(sef);
      await sef.saveEvent(event);
      await ece.syncOnline(choirId);
      await ece.answerEvent(event, RsvpAnswer.maybe);
      await ece.answerEvent(event, RsvpAnswer.coming);
      expect(work.rsvps.single.answer, RsvpAnswer.coming);
      await ece.answerEvent(event, null);
      expect(work.rsvps, isEmpty);
      expect(ece.myRsvp(event), isNull);
    });

    test('deleting an event deletes its answers', () async {
      final sef = await storeFor('sef');
      final ece = await storeFor('ece');
      final event = rehearsal(sef);
      await sef.saveEvent(event);
      await ece.syncOnline(choirId);
      await ece.answerEvent(event, RsvpAnswer.coming);
      await sef.syncOnline(choirId);
      await sef.removeEvent(event);
      expect(work.events, isEmpty);
      expect(work.rsvps, isEmpty);
      expect(sef.rsvps, isEmpty);
      // Answering an event that is gone is refused and changes nothing here.
      await expectLater(
        ece.answerEvent(event, RsvpAnswer.maybe),
        throwsA(isA<ChoirBackendException>()),
      );
      expect(ece.myRsvp(event)?.answer, RsvpAnswer.coming);
    });

    test('only events within a week reach Today, soonest first', () async {
      final sef = await storeFor('sef');
      final far = rehearsal(sef, inDays: const Duration(days: 20));
      await sef.saveEvent(far);
      expect(sef.nextEvent(), isNull);
      final near = rehearsal(sef, inDays: const Duration(days: 5));
      final nearer = rehearsal(sef, inDays: const Duration(days: 1));
      await sef.saveEvent(near);
      await sef.saveEvent(nearer);
      expect(sef.nextEvent()?.$2.id, nearer.id);
      final past = rehearsal(sef, inDays: const Duration(days: -1));
      await sef.saveEvent(past);
      expect(sef.nextEvent()?.$2.id, nearer.id);
    });
  });

  group('ready for rehearsal', () {
    test('a singer marks a piece ready; the conductor counts it', () async {
      final sef = await storeFor('sef');
      final a = await publishWork(sef);
      final ece = await storeFor('ece');
      final aylin = await storeFor('aylin');
      await ece.setReady(a, 'p1', ready: true);
      expect(ece.isReady(a.id, 'p1'), isTrue);

      await sef.syncOnline(choirId);
      expect(sef.readyIn(a, 'p1', ChoirPart.soprano), 1);
      expect(sef.readyIn(a, 'p1', ChoirPart.alto), 0);
      // Like "sent", the rest of the choir sees who marked it.
      await aylin.syncOnline(choirId);
      expect(aylin.readyMarks.single.memberId, 'ece');

      await ece.setReady(a, 'p1', ready: false);
      await sef.syncOnline(choirId);
      expect(sef.readyIn(a, 'p1', ChoirPart.soprano), 0);
      expect(work.readyMarks, isEmpty);
    });

    test(
      'the conductor has nothing to mark; an unknown piece is refused',
      () async {
        final sef = await storeFor('sef');
        final a = await publishWork(sef);
        final ece = await storeFor('ece');
        await sef.setReady(a, 'p1', ready: true);
        expect(work.readyMarks, isEmpty);
        await expectLater(
          sef.remote!.setReady(choirId, a.id, 'p1', ready: true),
          throwsA(isA<ChoirBackendException>()),
        );
        await expectLater(
          ece.setReady(a, 'nope', ready: true),
          throwsA(isA<ChoirBackendException>()),
        );
        expect(ece.isReady(a.id, 'nope'), isFalse);
      },
    );

    test(
      'the ladder step never moves back and never leaves the device',
      () async {
        final sef = await storeFor('sef');
        final a = await publishWork(sef);
        final ece = await storeFor('ece');
        expect(ece.ladderStep(a.id, 'p1'), isNull);
        await ece.reachStep(a.id, 'p1', PartStep.together);
        await ece.reachStep(a.id, 'p1', PartStep.lead);
        expect(ece.ladderStep(a.id, 'p1'), PartStep.together);
        // A sync replaces the mirror; the device's own trace stays.
        await ece.syncOnline(choirId);
        expect(ece.ladderStep(a.id, 'p1'), PartStep.together);
        await sef.syncOnline(choirId);
        expect(sef.ladder, isEmpty);
      },
    );
  });

  group('this device', () {
    Future<ChoirStore> local(MemoryChoirPersistence p) async {
      final root = await Directory('${tmp.path}/local').create(recursive: true);
      final store = ChoirStore(
        persistence: p,
        mediaRoot: () async => root,
        clock: now,
      );
      await store.load();
      return store;
    }

    test('calendar, answers and ladder survive a restart', () async {
      final disk = MemoryChoirPersistence();
      final store = await local(disk);
      final choir = await store.createChoir('Oda Korosu', 'Şef');
      final event = ChoirEvent(
        id: store.newHex(),
        choirId: choir.id,
        kind: EventKind.rehearsal,
        title: 'Prova',
        startsAt: now().add(const Duration(days: 2)),
        createdAt: now(),
      );
      await store.saveEvent(event);
      await store.answerEvent(event, RsvpAnswer.coming);
      await store.reachStep('a1', 'p1', PartStep.carry);

      final again = await local(disk);
      expect(again.eventsOf(choir.id).single.title, 'Prova');
      expect(again.myRsvp(event)?.answer, RsvpAnswer.coming);
      expect(again.ladderStep('a1', 'p1'), PartStep.carry);
    });

    test('a store written before the calendar still opens', () async {
      final disk = MemoryChoirPersistence();
      final store = await local(disk);
      await store.createChoir('Oda Korosu', 'Şef');
      disk.document!
        ..remove('events')
        ..remove('rsvps')
        ..remove('readyMarks')
        ..remove('ladder');
      final again = await local(disk);
      expect(again.loadError, isNull);
      expect(again.choirs.single.name, 'Oda Korosu');
      expect(again.events, isEmpty);
    });

    test('the choir package carries the calendar to a singer', () async {
      final store = await local(MemoryChoirPersistence());
      final choir = await store.createChoir('Oda Korosu', 'Şef');
      await store.saveEvent(
        ChoirEvent(
          id: store.newHex(),
          choirId: choir.id,
          kind: EventKind.concert,
          title: 'Konser',
          startsAt: now().add(const Duration(days: 30)),
          createdAt: now(),
        ),
      );
      final path = await ChoirBundles(
        store,
        () async => tmp,
      ).exportChoir(choir);

      final root = await Directory('${tmp.path}/singer').create();
      final singer = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => root,
        clock: now,
      );
      await singer.load();
      final bundles = ChoirBundles(singer, () async => tmp);
      final result = await bundles.open(path);
      expect(result.outcome, BundleOutcome.needsJoin);
      await bundles.join(
        result.preview!,
        displayName: 'Mert',
        part: ChoirPart.alto,
      );
      expect(singer.eventsOf(choir.id).single.title, 'Konser');
    });

    test('leaving a choir and deleting data remove all of it', () async {
      final store = await local(MemoryChoirPersistence());
      final choir = await store.createChoir('Oda Korosu', 'Şef');
      final event = ChoirEvent(
        id: store.newHex(),
        choirId: choir.id,
        kind: EventKind.rehearsal,
        title: 'Prova',
        startsAt: now().add(const Duration(days: 2)),
        createdAt: now(),
      );
      await store.saveEvent(event);
      await store.answerEvent(event, RsvpAnswer.maybe);
      await store.forgetChoir(choir);
      expect(store.events, isEmpty);
      expect(store.rsvps, isEmpty);

      await store.reachStep('a1', 'p1', PartStep.lead);
      await store.clearAll();
      expect(store.ladder, isEmpty);
    });
  });

  group('screens', () {
    Widget app(ChoirStore store, Widget home) => ChoirScope(
      store: store,
      bundles: ChoirBundles(store, () async => tmp),
      files: _Files(),
      newPlayer: _Player.new,
      newCapture: _Capture.new,
      workDirectory: () async => tmp,
      child: MaterialApp(
        theme: trainerTheme(),
        locale: const Locale('tr'),
        supportedLocales: const [Locale('en'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a singer answers from the event page', (tester) async {
      late ChoirStore sef, ece;
      late ChoirEvent event;
      await tester.runAsync(() async {
        sef = await storeFor('sef');
        event = rehearsal(sef);
        await sef.saveEvent(event);
        ece = await storeFor('ece');
      });
      await tester.pumpWidget(app(ece, ChoirScreen(choirId: choirId)));
      await tester.pumpAndSettle();
      expect(find.text('1 yaklaşan etkinlik'), findsOneWidget);
      await tap(tester, find.byKey(const Key('choir_events')));
      expect(find.byKey(const Key('event_new')), findsNothing);
      await tap(tester, find.byKey(Key('event_${event.id}')));
      expect(find.text('GELİYOR MUSUN?'), findsOneWidget);
      expect(find.text('Yanıtını yalnız sen ve şef görür.'), findsOneWidget);

      await tap(tester, find.byKey(const Key('rsvp_notComing')));
      expect(work.rsvps.single.answer, RsvpAnswer.notComing);
      // A reason can be added for the conductor.
      await tester.enterText(find.byKey(const Key('rsvp_note')), 'Sınavım var');
      await tap(tester, find.byKey(const Key('rsvp_note_save')));
      expect(work.rsvps.single.note, 'Sınavım var');

      // Tapping the chosen answer again takes it back.
      await tap(tester, find.byKey(const Key('rsvp_notComing')));
      expect(work.rsvps, isEmpty);
      await tester.runAsync(() => sef.syncOnline(choirId));
    });

    testWidgets('the conductor sees who answered what, by name', (
      tester,
    ) async {
      late ChoirStore sef;
      late ChoirEvent event;
      await tester.runAsync(() async {
        sef = await storeFor('sef');
        event = rehearsal(sef);
        await sef.saveEvent(event);
        final ece = await storeFor('ece');
        await ece.answerEvent(event, RsvpAnswer.coming);
        final aylin = await storeFor('aylin');
        await aylin.answerEvent(
          event,
          RsvpAnswer.notComing,
          note: 'Şehir dışı',
        );
        await sef.syncOnline(choirId);
      });
      await tester.pumpWidget(app(sef, EventScreen(eventId: event.id)));
      await tester.pumpAndSettle();
      expect(
        find.text('1 geliyor · 0 belki · 1 gelemiyor · 1 yanıt yok'),
        findsOneWidget,
      );
      expect(find.textContaining('Şehir dışı'), findsOneWidget);
      // Someone who has not answered is not listed as absent.
      expect(find.textContaining('Yanıt yok'), findsOneWidget);
      expect(find.text('GELİYOR MUSUN?'), findsNothing);
      expect(find.byKey(const Key('event_edit')), findsOneWidget);
    });

    testWidgets('the conductor adds an event from the calendar', (
      tester,
    ) async {
      late ChoirStore sef;
      await tester.runAsync(() async => sef = await storeFor('sef'));
      await tester.pumpWidget(app(sef, EventsScreen(choirId: choirId)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('events_empty')), findsOneWidget);
      await tap(tester, find.byKey(const Key('event_new')));

      // Without a title and a date nothing is saved.
      await tap(tester, find.byKey(const Key('event_save')));
      expect(work.events, isEmpty);
      expect(find.text('Başlık ve tarih gerekli.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('event_title')),
        'Genel prova',
      );
      await tap(tester, find.byKey(const Key('event_kind_concert')));
      await tap(tester, find.byKey(const Key('event_when')));
      final ok = MaterialLocalizations.of(
        tester.element(find.byType(EventEditor)),
      ).okButtonLabel;
      // Date, then time: each dialog is confirmed with its default.
      await tap(tester, find.text(ok));
      await tap(tester, find.text(ok));
      expect(find.text('Tarih ve saat seç'), findsNothing);
      // The earlier message sits over the button until it times out.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('event_save')));

      final saved = work.events.single;
      expect(saved.title, 'Genel prova');
      expect(saved.kind, EventKind.concert);
      expect(find.byKey(Key('event_${saved.id}')), findsOneWidget);
    });

    testWidgets('"ready" opens only after the last ladder step', (
      tester,
    ) async {
      late ChoirStore sef, ece;
      late Assignment a;
      await tester.runAsync(() async {
        sef = await storeFor('sef');
        a = await publishWork(sef);
        ece = await storeFor('ece');
        await ece.reachStep(a.id, 'p1', PartStep.together);
      });
      Widget screen() => app(
        ece,
        PracticeScreen(
          piece: a.pieces.single,
          part: ChoirPart.soprano,
          assignmentId: a.id,
        ),
      );
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      final toggle = find.byKey(const Key('practice_ready_switch'));
      expect(tester.widget<Switch>(toggle).onChanged, isNull);
      expect(find.textContaining('En son basamak: 3/5'), findsOneWidget);

      await tester.runAsync(() => ece.reachStep(a.id, 'p1', PartStep.alone));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggle).onChanged, isNotNull);
      await tap(tester, toggle);
      expect(work.readyMarks.single.memberId, 'ece');
      expect(ece.isReady(a.id, 'p1'), isTrue);
      // The card says whose word it is.
      expect(find.textContaining('ölçüm değil'), findsOneWidget);
    });
  });
}
