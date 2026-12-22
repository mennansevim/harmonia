// KORO-GIRIS-01: the choir module's front door and home page. One main
// action in every state, the right assignment first, an answer that keeps
// its note.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_arc.dart';
import 'package:resonia/choir/app/choir_home_cards.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/choir_tab.dart';
import 'package:resonia/choir/app/events_screen.dart';
import 'package:resonia/choir/app/review_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'support/choir_lab.dart';
import 'support/fake_choir_backend.dart';

void main() {
  late ChoirLab lab;
  setUp(() async => lab = await ChoirLab.open());
  tearDown(() => lab.close());

  Finder key(String k) => find.byKey(Key(k));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> show(
    WidgetTester tester,
    ChoirStore store,
    Widget home, {
    ChoirBackend? backend,
  }) async {
    tester.view.physicalSize = const Size(1170, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    Widget app = MaterialApp(
      theme: trainerTheme(),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('en'), Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );
    if (backend != null) {
      final online = OnlineChoirController(backend, now: () => lab.server.now)
        ..start();
      addTearDown(online.dispose);
      app = OnlineChoirScope(controller: online, child: app);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ChoirScope(
        store: store,
        bundles: ChoirBundles(store, () async => lab.tmp),
        files: FakeFiles(),
        newPlayer: FakePlayer.new,
        newCapture: () => FakeCapture(() => AudioRouteKind.wired),
        workDirectory: () async => lab.tmp,
        child: app,
      ),
    );
    await settle(tester);
  }

  Future<ChoirStore> emptyPhone(WidgetTester tester) async {
    late ChoirStore store;
    await tester.runAsync(() async {
      store = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => Directory(lab.tmp.path),
        clock: () => lab.server.now,
      );
      await store.load();
    });
    return store;
  }

  FakeChoirBackend as(String user) =>
      FakeChoirBackend(lab.server, signedInAs: user);

  ChoirEvent rehearsal(EventKind kind) => ChoirEvent(
    id: 'e1',
    choirId: lab.choirId,
    kind: kind,
    title: 'Salı provası',
    startsAt: lab.server.now.add(const Duration(days: 1)),
    createdAt: lab.server.now,
  );

  group('front door', () {
    const door = Scaffold(body: ChoirTab());

    testWidgets('each state before a choir has one main action', (
      tester,
    ) async {
      final store = await emptyPhone(tester);
      await show(tester, store, door);
      expect(find.byType(BigButton), findsOneWidget);
      expect(key('choir_open_package'), findsOneWidget);

      await show(tester, store, door, backend: FakeChoirBackend(lab.server));
      expect(find.byType(BigButton), findsOneWidget);
      expect(find.text('Koroda yerini al'), findsOneWidget);
      expect(key('online_sign_in_setup'), findsOneWidget);
      expect(key('online_delete_account'), findsNothing);

      await show(tester, store, door, backend: as('yeni'));
      expect(find.byType(BigButton), findsOneWidget);
      expect(find.text('Kodla katıl'), findsOneWidget);
      expect(find.text('Koro kur'), findsOneWidget);
    });

    testWidgets('an account without an e-mail is still named', (tester) async {
      await show(tester, await emptyPhone(tester), door, backend: as('yeni'));
      expect(find.text('Giriş yapıldı'), findsOneWidget);
      expect(find.textContaining('olarak girildi'), findsNothing);
      expect(key('online_sign_out'), findsOneWidget);
    });

    testWidgets('a request waits, is checked again and opens the choir', (
      tester,
    ) async {
      final store = await emptyPhone(tester);
      late String request;
      await tester.runAsync(() async {
        final code = await as('sef').createInvite(lab.choirId);
        request = await as('deniz').requestJoin(code, 'Deniz', ChoirPart.tenor);
      });
      await show(tester, store, door, backend: as('deniz'));
      expect(find.text('Şef onayı bekleniyor'), findsOneWidget);
      expect(find.byType(BigButton), findsOneWidget);
      expect(key('online_request_$request'), findsOneWidget);

      await tester.runAsync(() => as('sef').decideJoin(request, approve: true));
      await tap(tester, key('online_waiting_check'));
      expect(find.text('Şef onayı bekleniyor'), findsNothing);
      expect(key('online_choir_${lab.choirId}'), findsOneWidget);
    });

    testWidgets('a request can be withdrawn', (tester) async {
      final store = await emptyPhone(tester);
      late String request;
      await tester.runAsync(() async {
        final code = await as('sef').createInvite(lab.choirId);
        request = await as('deniz').requestJoin(code, 'Deniz', null);
      });
      await show(tester, store, door, backend: as('deniz'));
      await tap(tester, key('online_request_$request'));
      expect(find.text('Koroda yerini al'), findsOneWidget);
    });

    testWidgets('offline never says there is no choir', (tester) async {
      final backend = as('ece')..offline = true;
      await show(tester, await emptyPhone(tester), door, backend: backend);
      expect(find.text('Koroda yerini al'), findsNothing);
      expect(find.byType(BigButton), findsOneWidget);
      backend.offline = false;
      await tap(tester, find.text('Yeniden dene'));
      expect(key('online_choir_${lab.choirId}'), findsOneWidget);
    });
  });

  group('singer home', () {
    Widget home() => ChoirScreen(choirId: lab.choirId);

    testWidgets('the next work is the one still to send, not a late one', (
      tester,
    ) async {
      late ChoirStore ece;
      final late_ = lab.assignment(
        id: 'gec',
        title: 'Geçen hafta',
        dueAt: lab.server.now.add(const Duration(days: 1)),
      );
      lab.pass(const Duration(days: 4));
      final now = lab.server.now;
      final next = lab.assignment(
        id: 'bu',
        title: 'Bu hafta',
        dueAt: now.add(const Duration(days: 4)),
      );
      await tester.runAsync(() async {
        final sef = await lab.phone('sef');
        await sef.publish(late_);
        await sef.publish(next);
        ece = await lab.phone('ece');
      });
      nextId() => nextWork(ece, ece.assignmentsOf(lab.choirId))?.id;
      expect(nextId(), 'bu');
      await show(tester, ece, home());
      expect(find.byType(BigButton), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NextWorkCard),
          matching: find.text('Bu hafta'),
        ),
        findsOneWidget,
      );
      // Pushed on its own, the page still lists the other one.
      expect(key('assignment_gec'), findsOneWidget);

      // Everything of this week sent: the late one is what is owed.
      await tester.runAsync(() async {
        for (final p in ['p1', 'p2']) {
          await ece.markSent(await lab.draft(ece, next, piece: p));
        }
      });
      expect(nextId(), 'gec');
      // All sent: this week's again, without a call to action.
      await tester.runAsync(() async {
        for (final p in ['p1', 'p2']) {
          await ece.markSent(await lab.draft(ece, late_, piece: p));
        }
      });
      expect(nextId(), 'bu');
      await settle(tester);
      expect(find.text('Hepsi gönderildi'), findsOneWidget);
      expect(find.byType(BigButton), findsNothing);
      expect(key('choir_open_work'), findsOneWidget);
    });

    testWidgets('an answer given here keeps the note for the conductor', (
      tester,
    ) async {
      late ChoirStore ece;
      final event = rehearsal(EventKind.rehearsal);
      await tester.runAsync(() async {
        await (await lab.phone('sef')).saveEvent(event);
        ece = await lab.phone('ece');
        await ece.answerEvent(event, RsvpAnswer.maybe, note: 'Geç kalırım');
      });
      await show(tester, ece, home());
      await tap(tester, key('home_rsvp_coming'));
      final sent = lab.work.rsvps.single;
      expect((sent.answer, sent.note), (RsvpAnswer.coming, 'Geç kalırım'));
      // The chosen answer again takes it back.
      await tap(tester, key('home_rsvp_coming'));
      expect(lab.work.rsvps, isEmpty);
      expect(find.text('Yanıtını yalnız sen ve şef görür.'), findsOneWidget);
      await tap(tester, key('choir_next_event'));
      expect(find.byType(EventScreen), findsOneWidget);
    });

    testWidgets('no part yet is not "no assignments"', (tester) async {
      late ChoirStore deniz;
      await tester.runAsync(() async {
        final sef = as('sef');
        final code = await sef.createInvite(lab.choirId);
        await sef.decideJoin(
          await as('deniz').requestJoin(code, 'Deniz', null),
          approve: true,
        );
        await (await lab.phone('sef')).publish(lab.assignment());
        deniz = await lab.phone('deniz');
      });
      await show(tester, deniz, home());
      expect(find.textContaining('Partin henüz belirlenmedi.'), findsOneWidget);
      expect(find.textContaining('ödev yok'), findsNothing);
    });
  });

  group('conductor home', () {
    testWidgets('one main action: listen, else a new assignment', (
      tester,
    ) async {
      late ChoirStore sef;
      final a = lab.assignment();
      await tester.runAsync(() async {
        sef = await lab.phone('sef');
        await sef.publish(a);
      });
      await show(tester, sef, ChoirScreen(choirId: lab.choirId));
      expect(find.byType(BigButton), findsOneWidget);
      expect(key('choir_queue'), findsNothing);
      expect(find.textContaining('0 / 4 kayıt geldi'), findsOneWidget);

      await tester.runAsync(() async {
        final ece = await lab.phone('ece');
        await ece.markSent(await lab.draft(ece, a));
        await sef.syncOnline(lab.choirId);
      });
      await settle(tester);
      expect(find.byType(BigButton), findsOneWidget);
      expect(find.textContaining('1 / 4 kayıt geldi'), findsOneWidget);
      expect(key('choir_new_assignment'), findsOneWidget);
      await tester.tap(key('choir_queue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ReviewScreen), findsOneWidget);
    });

    testWidgets('no answer is counted apart from not coming', (tester) async {
      late ChoirStore sef;
      final event = rehearsal(EventKind.rehearsal);
      await tester.runAsync(() async {
        sef = await lab.phone('sef');
        await sef.saveEvent(event);
        final ece = await lab.phone('ece');
        await ece.answerEvent(event, RsvpAnswer.notComing);
        await sef.syncOnline(lab.choirId);
      });
      await show(tester, sef, ChoirScreen(choirId: lab.choirId));
      expect(find.text('1 gelemiyor'), findsOneWidget);
      expect(find.text('1 yanıt yok'), findsOneWidget);
      // Two singers: numbers only, no drawing.
      expect(find.byType(ChoirArc), findsNothing);
      expect(key('home_rsvp_coming'), findsNothing);
    });

    testWidgets('a choir without singers starts with inviting them', (
      tester,
    ) async {
      final store = await emptyPhone(tester);
      late Choir choir;
      await tester.runAsync(
        () async => choir = await store.createChoir('Oda', 'Ayşe'),
      );
      await show(tester, store, ChoirScreen(choirId: choir.id));
      expect(key('choir_invite'), findsOneWidget);
      expect(find.byType(BigButton), findsOneWidget);
    });
  });

  test('the arc places every singer once, sections left to right', () {
    for (final n in [1, 2, 6, 13, 29, 60, 120]) {
      final seats = arcSeats(n);
      expect(seats.length, n);
      expect(seats.toSet().length, n, reason: '$n singers');
      for (var i = 1; i < n; i++) {
        expect(
          seats[i].direction,
          lessThanOrEqualTo(seats[i - 1].direction + 1e-9),
        );
      }
    }
    expect(arcSeats(0), isEmpty);
    expect(
      ChoirArc.empty().seats.map((s) => s.$2).toSet(),
      {SeatLook.out},
      reason: 'a choir without singers shows nobody',
    );
    final sorted = ChoirArc.arrange([
      (null, SeatLook.quiet),
      (ChoirPart.bass, SeatLook.full),
      (ChoirPart.soprano, SeatLook.half),
    ]);
    expect(
      [for (final s in sorted) s.$1],
      [ChoirPart.soprano, ChoirPart.bass, null],
    );
  });
}
