// KORO-GIRIS-02: a choir opens on its home page. A singer lands there right
// after the approval; the roster is one tap further.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/choir_home_cards.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/choir/online/online_choir_screen.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'support/choir_lab.dart';
import 'support/fake_choir_backend.dart';

void main() {
  late ChoirLab lab;
  setUp(() async => lab = await ChoirLab.open());
  tearDown(() => lab.close());

  Finder key(String k) => find.byKey(Key(k));
  FakeChoirBackend as(String user) =>
      FakeChoirBackend(lab.server, signedInAs: user);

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

  /// [user]'s phone in choir mode, the choir not read onto it yet.
  Future<ChoirStore> phone(
    WidgetTester tester,
    String user, {
    Future<void> Function()? beforePull,
  }) async {
    tester.view.physicalSize = const Size(1170, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late ChoirStore store;
    late TrainerStore trainer;
    await tester.runAsync(() async {
      store = await lab.phone(user, synced: false);
      lab.remotes[user]!.beforePull = beforePull;
      trainer = TrainerStore(MemoryTrainerPersistence());
      await trainer.load();
      trainer.appMode = 'choir';
    });
    final online = OnlineChoirController(as(user), now: () => lab.server.now)
      ..start();
    addTearDown(online.dispose);
    // Built once by the app too: forgets the choirs I am no longer in.
    final mirror = OnlineMirrorSync(store, online);
    addTearDown(mirror.dispose);
    await tester.pumpWidget(
      TrainerScope(
        store: trainer,
        audio: TrainerAudio(),
        liveAudio: false,
        child: ChoirScope(
          store: store,
          bundles: ChoirBundles(store, () async => lab.tmp),
          files: FakeFiles(),
          newPlayer: FakePlayer.new,
          newCapture: () => FakeCapture(() => AudioRouteKind.wired),
          workDirectory: () async => lab.tmp,
          child: OnlineChoirScope(
            controller: online,
            child: MaterialApp(
              theme: trainerTheme(),
              locale: const Locale('tr'),
              supportedLocales: const [Locale('en'), Locale('tr')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: const HomeShell(),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    return store;
  }

  testWidgets('the approval opens the choir home without another tap', (
    tester,
  ) async {
    late String request;
    await tester.runAsync(() async {
      final code = await as('sef').createInvite(lab.choirId);
      request = await as('deniz').requestJoin(code, 'Deniz', ChoirPart.alto);
      await (await lab.phone('sef')).publish(lab.assignment());
    });
    final store = await phone(tester, 'deniz');
    expect(find.text('Şef onayı bekleniyor'), findsOneWidget);
    expect(store.isOnline(lab.choirId), isFalse);

    await tester.runAsync(() => as('sef').decideJoin(request, approve: true));
    await tap(tester, key('online_waiting_check'));
    expect(find.byType(OnlineChoirScreen), findsNothing);
    expect(key('choir_tab_home'), findsOneWidget);
    expect(find.byType(NextWorkCard), findsOneWidget);
  });

  testWidgets('a failed read leaves the list, and a tap tries again', (
    tester,
  ) async {
    await phone(
      tester,
      'ece',
      beforePull: () async =>
          throw const ChoirBackendException(BackendProblem.offline),
    );
    expect(key('choir_tab_home'), findsNothing);
    expect(key('online_choir_${lab.choirId}'), findsOneWidget);

    lab.remotes['ece']!.beforePull = null;
    await tap(tester, key('online_choir_${lab.choirId}'));
    expect(key('choir_tab_home'), findsOneWidget);
    expect(find.byType(OnlineChoirScreen), findsNothing);
  });

  testWidgets('a singer reaches the roster from the home page and can leave', (
    tester,
  ) async {
    await phone(tester, 'ece');
    expect(key('choir_tab_home'), findsOneWidget);
    await tap(tester, key('choir_members'));
    expect(find.byType(OnlineChoirScreen), findsOneWidget);
    // Both are on the home page she came from.
    expect(key('open_online_work'), findsNothing);
    expect(key('open_online_events'), findsNothing);

    await tap(tester, find.text('Korodan ayrıl'));
    await tap(tester, key('confirm_yes'));
    expect(lab.server.member(lab.choirId, 'ece'), isNull);
    expect(find.byType(OnlineChoirScreen), findsNothing);
    expect(find.text('Koroda yerini al'), findsOneWidget);
  });

  testWidgets('a conductor taps the choir; without Drive its set-up opens', (
    tester,
  ) async {
    final drive = lab.server.drives.remove(lab.choirId)!;
    await phone(tester, 'sef');
    // Never by itself for the conductor.
    await tap(tester, key('online_choir_${lab.choirId}'));
    expect(find.byType(OnlineChoirScreen), findsOneWidget);
    expect(key('drive_row'), findsOneWidget);

    lab.server.drives[lab.choirId] = drive;
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    await tap(tester, key('online_choir_${lab.choirId}'));
    expect(key('choir_tab_home'), findsOneWidget);
    expect(key('choir_tab_members'), findsOneWidget);
    expect(key('choir_members'), findsNothing);
  });

  testWidgets('answering a rehearsal moves nothing below it', (tester) async {
    await tester.runAsync(() async {
      final sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
      await sef.saveEvent(
        ChoirEvent(
          id: 'e1',
          choirId: lab.choirId,
          kind: EventKind.rehearsal,
          title: 'Salı provası',
          startsAt: lab.server.now.add(const Duration(days: 1)),
          createdAt: lab.server.now,
        ),
      );
    });
    await phone(tester, 'ece');
    double top() => tester.getTopLeft(find.byType(NextWorkCard)).dy;
    final before = top();
    await tap(tester, key('home_rsvp_coming'));
    expect(lab.work.rsvps, hasLength(1));
    expect(top(), before);
    expect(find.byType(ChoirScreen), findsOneWidget);
  });
}
