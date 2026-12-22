// Visual tour of the choir module's entry (KORO-GIRIS-01): every state a
// person can arrive in. For design review, not a regression gate:
//   flutter test test/choir/choir_entry_tour_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_tab.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/online/online_choir_controller.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';
import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'support/choir_lab.dart';
import 'support/fake_choir_backend.dart';

const _dir = String.fromEnvironment('TOUR_DIR');

void main() {
  testWidgets('choir entry tour', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    view.devicePixelRatio = 3;
    view.padding = const FakeViewPadding(top: 141, bottom: 102);
    view.viewPadding = const FakeViewPadding(top: 141, bottom: 102);
    addTearDown(view.reset);
    addTearDown(() => TC.use(TrainerBrightness.light));

    late final ChoirLab lab;
    late final TrainerStore trainer;
    late final ChoirStore none;
    await tester.runAsync(() async {
      lab = await ChoirLab.open();
      final c = lab.server.choirs.single;
      lab.server.choirs[0] = Choir(
        id: c.id,
        name: 'Kadıköy Oda Korosu',
        conductorId: c.conductorId,
        createdAt: c.createdAt,
      );
      none = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => lab.tmp,
        clock: () => lab.server.now,
      );
      await none.load();
      trainer = TrainerStore(MemoryTrainerPersistence());
      await trainer.load();
      trainer.appMode = 'choir';
    });

    final boundary = GlobalKey();
    var n = 0;

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shot(String name) async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_dir/${(++n).toString().padLeft(2, '0')}_$name.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    Future<void> show(
      String name,
      ChoirStore store, {
      FakeChoirBackend? backend,
      Widget home = const HomeShell(),
      Size size = const Size(390, 844),
      double scale = 1,
      TrainerBrightness brightness = TrainerBrightness.light,
      Locale locale = const Locale('tr'),
      bool scroll = false,
    }) async {
      view.physicalSize = size * 3;
      TC.use(brightness);
      OnlineChoirController? online;
      if (backend != null) {
        online = OnlineChoirController(backend, now: () => lab.server.now)
          ..start();
      }
      Widget app = MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: trainerTheme(),
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      );
      if (online != null) {
        app = OnlineChoirScope(controller: online, child: app);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: TrainerScope(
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
              child: app,
            ),
          ),
        ),
      );
      await settle();
      await shot(name);
      if (scroll) {
        final list = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .hitTestable();
        final pos = tester.state<ScrollableState>(list.last).position;
        if (pos.maxScrollExtent > 4) {
          pos.jumpTo(pos.maxScrollExtent);
          await settle();
          await shot('${name}_alt');
        }
      }
      expect(tester.takeException(), isNull, reason: name);
      await tester.pumpWidget(const SizedBox());
      online?.dispose();
    }

    FakeChoirBackend out() => FakeChoirBackend(lab.server);
    FakeChoirBackend as(String user) =>
        FakeChoirBackend(lab.server, signedInAs: user);

    // Before a choir.
    await show('giris_oturumsuz', none, backend: out(), scroll: true);
    await show(
      'giris_oturumsuz_koyu',
      none,
      backend: out(),
      brightness: TrainerBrightness.dark,
    );
    await show(
      'giris_oturumsuz_kucuk_buyukyazi',
      none,
      backend: out(),
      size: const Size(320, 640),
      scale: 1.8,
      scroll: true,
    );
    await show(
      'giris_oturumsuz_en',
      none,
      backend: out(),
      locale: const Locale('en'),
    );
    await show('giris_sunucusuz', none);
    await show('giris_oturumlu_korosuz', none, backend: as('yeni'));
    await tester.runAsync(() async {
      final sef = as('sef');
      final code = await sef.createInvite(lab.choirId);
      await as('deniz').requestJoin(code, 'Deniz', ChoirPart.tenor);
    });
    await show('giris_onay_bekliyor', none, backend: as('deniz'), scroll: true);
    await show('giris_cevrimdisi', none, backend: as('deniz')..offline = true);
    await show(
      'koro_listesi',
      none,
      backend: as('sef'),
      home: const ChoirTab(asTab: false),
      scroll: true,
    );

    // A member whose choir is not on this phone yet.
    await show('giris_uye_yeni_telefon', none, backend: as('ece'));

    // With a choir.
    late final ChoirStore sef, ece, bos, yalniz, cihaz, lider;
    late final Choir cihazKoro;
    await tester.runAsync(() async {
      bos = await lab.phone('aylin');
      Future<ChoirStore> device(String name) async {
        final s = ChoirStore(
          persistence: MemoryChoirPersistence(),
          mediaRoot: () async => lab.tmp,
          clock: () => lab.server.now,
        );
        await s.load();
        return s;
      }

      yalniz = await device('yalniz');
      await yalniz.createChoir('Ankara Polifonik Kadın Korosu Derneği', 'Şef');
      cihaz = await device('cihaz');
      cihazKoro = await cihaz.createChoir('Oda Korosu', 'Mert');
      cihaz.choirs[0] = Choir(
        id: cihazKoro.id,
        name: cihazKoro.name,
        conductorId: 'sef-9',
        createdAt: cihazKoro.createdAt,
      );
      cihaz.members
        ..clear()
        ..add(
          ChoirMember(
            choirId: cihazKoro.id,
            userId: cihaz.myId,
            displayName: 'Mert',
            role: ChoirRole.singer,
            part: ChoirPart.tenor,
            joinedAt: cihazKoro.createdAt,
          ),
        );
    });
    await show('sef_yeni_koro', yalniz, scroll: true);
    await show('korist_cihaz_korosu', cihaz, scroll: true);
    await show('korist_bos', bos, backend: as('aylin'), scroll: true);
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
    });
    await show('sef_bos', sef, backend: as('sef'), scroll: true);
    await tester.runAsync(() async {
      final now = lab.server.now;
      final a = lab.assignment(
        title: 'Kasım 2. hafta',
        dueAt: now.add(const Duration(days: 4)),
      );
      await sef.publish(a);
      await sef.publish(
        lab.assignment(
          id: 'a2',
          title: 'Bahar konseri açılışı',
          dueAt: now.add(const Duration(days: 11)),
          pieces: [
            AssignmentPiece(
              id: 'p1',
              title: 'Uzun ince bir yoldayım',
              mode: PieceMode.lyrics,
              fromMeasure: 1,
              toMeasure: 24,
            ),
          ],
        ),
      );
      final e = ChoirEvent(
        id: 'e1',
        choirId: lab.choirId,
        kind: EventKind.rehearsal,
        title: 'Salı provası',
        startsAt: now.add(const Duration(days: 1, hours: 1)),
        createdAt: now,
        place: 'Kültür Merkezi, 2. salon',
      );
      await sef.saveEvent(e);
      ece = await lab.phone('ece');
      await ece.markSent(await lab.draft(ece, a));
      final aylin = await lab.phone('aylin');
      await aylin.answerEvent(e, RsvpAnswer.coming);
      await sef.syncOnline(lab.choirId);
    });
    await show('korist_koro', ece, backend: as('ece'), scroll: true);
    await show(
      'korist_koro_koyu',
      ece,
      backend: as('ece'),
      brightness: TrainerBrightness.dark,
    );
    await show(
      'korist_koro_kucuk_buyukyazi',
      ece,
      backend: as('ece'),
      size: const Size(320, 640),
      scale: 1.8,
      scroll: true,
    );
    await tester.runAsync(() async {
      // A section leader, and a choir big enough to stand in rows.
      final backend = as('sef');
      await backend.setSectionLeader(lab.choirId, 'ece', true);
      final code = await backend.createInvite(lab.choirId);
      final e = sef.event('e1')!;
      for (var i = 0; i < 26; i++) {
        final who = as('k$i');
        await backend.decideJoin(
          await who.requestJoin(code, 'Korist $i', ChoirPart.values[i % 4]),
          approve: true,
        );
        if (i % 5 == 4) continue;
        final phone = await lab.phone('k$i');
        await phone.answerEvent(
          e,
          i % 7 == 3
              ? RsvpAnswer.notComing
              : i % 6 == 2
              ? RsvpAnswer.maybe
              : RsvpAnswer.coming,
        );
      }
      lider = await lab.phone('ece');
      await sef.syncOnline(lab.choirId);
    });
    await show('partisyon_sefi', lider, backend: as('ece'));
    await show('sef_koro', sef, backend: as('sef'), scroll: true);
    await show(
      'sef_koro_kucuk_buyukyazi',
      sef,
      backend: as('sef'),
      size: const Size(320, 640),
      scale: 1.8,
      scroll: true,
    );
    await show(
      'sef_koro_koyu',
      sef,
      backend: as('sef'),
      brightness: TrainerBrightness.dark,
    );
    // The whole page at once: the legend with every answer.
    for (final (name, look) in [
      ('sef_koro_uzun', TrainerBrightness.light),
      ('sef_koro_uzun_koyu', TrainerBrightness.dark),
    ]) {
      await show(
        name,
        sef,
        backend: as('sef'),
        size: const Size(390, 1240),
        brightness: look,
      );
    }
    // The last read failed.
    await tester.runAsync(() async {
      lab.remotes['ece']!.beforePull = () async =>
          throw const ChoirBackendException(BackendProblem.offline);
      try {
        await lider.syncOnline(lab.choirId);
      } on ChoirBackendException {
        // The home says it.
      }
    });
    await show('korist_yenilenemedi', lider, backend: as('ece'));
    await tester.runAsync(lab.close);
  });
}
