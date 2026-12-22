// KORO-REF-01 F0 on screen: refresh when the app comes back, changing a
// published assignment, one voice part, and the shorter choir home.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/assignment_editor.dart';
import 'package:resonia/choir/app/assignment_screen.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/practice_screen.dart';
import 'package:resonia/choir/app/take_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/online/choir_backend.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/domain/music.dart' show VoicePart;
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/koro/melody_echo.dart';
import 'package:resonia/trainer/prepare/warm_up_screen.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'smf_reader_test.dart' as smf;
import 'support/choir_lab.dart';

void main() {
  late ChoirLab lab;
  setUp(() async => lab = await ChoirLab.open());
  tearDown(() => lab.close());

  Widget app(
    ChoirStore store,
    Widget home, {
    TrainerStore? trainer,
    bool liveAudio = false,
  }) {
    final choir = ChoirScope(
      store: store,
      bundles: ChoirBundles(store, () async => lab.tmp),
      files: FakeFiles(),
      newPlayer: FakePlayer.new,
      newCapture: () => FakeCapture(() => AudioRouteKind.wired),
      workDirectory: () async => lab.tmp,
      child: MaterialApp(
        theme: trainerTheme(),
        locale: const Locale('tr'),
        supportedLocales: const [Locale('en'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );
    return trainer == null
        ? choir
        : TrainerScope(
            store: trainer,
            audio: TrainerAudio(),
            liveAudio: liveAudio,
            child: choir,
          );
  }

  Future<TrainerStore> trainerStore({VoicePart? part}) async {
    final s = TrainerStore(MemoryTrainerPersistence());
    await s.load();
    s.appMode = 'choir';
    if (part != null) s.voicePart = part.name;
    return s;
  }

  /// Lets file and network work of the fakes finish, then draws.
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

  Finder key(String k) => find.byKey(Key(k));

  void tall(WidgetTester tester, [double height = 3600]) {
    tester.view.physicalSize = Size(1200, height);
    addTearDown(tester.view.reset);
  }

  Future<void> resume(WidgetTester tester) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    await settle(tester);
  }

  testWidgets('an assignment given on another phone is there on resume', (
    tester,
  ) async {
    late ChoirStore sef, ece;
    late TrainerStore trainer;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      ece = await lab.phone('ece');
      trainer = await trainerStore();
    });
    await tester.pumpWidget(app(ece, const HomeShell(), trainer: trainer));
    await settle(tester);
    await tap(tester, key('choir_tab_work'));
    expect(find.text('Hafta ödevi'), findsNothing);

    lab.pass(const Duration(minutes: 3));
    await tester.runAsync(
      () => sef.publish(lab.assignment(title: 'Hafta ödevi')),
    );
    await resume(tester);
    expect(key('work_a1'), findsOneWidget);

    // Changing tab reads too, when a minute has passed.
    final remote = lab.remotes['ece']!;
    final pulls = remote.pulls;
    await tap(tester, key('choir_tab_calendar'));
    expect(remote.pulls, pulls);
    lab.pass(const Duration(minutes: 2));
    await tap(tester, key('choir_tab_work'));
    expect(remote.pulls, pulls + 1);
  });

  testWidgets('nothing is read during a take or practice', (tester) async {
    late ChoirStore ece;
    late TrainerStore trainer;
    final a = lab.assignment();
    await tester.runAsync(() async {
      await (await lab.phone('sef')).publish(a);
      ece = await lab.phone('ece');
      trainer = await trainerStore();
    });
    await tester.pumpWidget(app(ece, const HomeShell(), trainer: trainer));
    await settle(tester);
    final remote = lab.remotes['ece']!;
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    for (final screen in <Widget>[
      TakeScreen(assignment: a, piece: a.pieces.first),
      PracticeScreen(piece: a.pieces.first, part: ChoirPart.soprano),
    ]) {
      lab.pass(const Duration(minutes: 5));
      final pulls = remote.pulls;
      nav.push(MaterialPageRoute<void>(builder: (_) => screen));
      // Playing and level meters keep these screens moving.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(remote.pulls, pulls, reason: '${screen.runtimeType}');
      nav.pop();
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(remote.pulls, pulls + 1, reason: '${screen.runtimeType}');
    }
  });

  testWidgets('offline is said with the time of the last read', (tester) async {
    tall(tester);
    late ChoirStore ece;
    late TrainerStore trainer;
    await tester.runAsync(() async {
      ece = await lab.phone('ece');
      trainer = await trainerStore();
    });
    await tester.pumpWidget(app(ece, const HomeShell(), trainer: trainer));
    await settle(tester);
    expect(find.textContaining('Son yenileme:'), findsOneWidget);

    final remote = lab.remotes['ece']!;
    remote.beforePull = () async =>
        throw const ChoirBackendException(BackendProblem.offline);
    lab.pass(const Duration(minutes: 2));
    await resume(tester);
    expect(find.textContaining('Yenilenemedi. Son bilgi:'), findsOneWidget);
    await tap(tester, key('choir_tab_work'));
    expect(
      find.textContaining('Yenilenemedi. Son bilgi:').hitTestable(),
      findsOneWidget,
    );
    remote.beforePull = null;
    await tap(tester, key('choir_sync_now').hitTestable());
    expect(find.textContaining('Yenilenemedi'), findsNothing);
    expect(find.text('Yenileniyor…'), findsNothing);
  });

  testWidgets('the home leaves out what the tabs hold', (tester) async {
    tall(tester);
    late ChoirStore sef;
    late TrainerStore trainer;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
      await sef.publish(lab.assignment(id: 'a2', title: 'Kyrie ödevi'));
      trainer = await trainerStore();
    });
    await tester.pumpWidget(app(sef, const HomeShell(), trainer: trainer));
    await settle(tester);
    for (final k in ['choir_events', 'choir_share', 'choir_league']) {
      expect(key(k).hitTestable(), findsNothing, reason: k);
    }
    expect(find.text('ece').hitTestable(), findsNothing);
    await tap(tester, key('choir_more'));
    for (final k in ['choir_range_board', 'choir_league', 'choir_festivals']) {
      expect(key(k).hitTestable(), findsOneWidget, reason: k);
    }

    // On its own the page is the only way to them, so they stay.
    await tester.pumpWidget(app(sef, ChoirScreen(choirId: lab.choirId)));
    await settle(tester);
    expect(key('choir_events'), findsOneWidget);
  });

  testWidgets('the choir part, not the personal one, sets the warm-up', (
    tester,
  ) async {
    tall(tester, 15000);
    late ChoirStore aylin;
    late TrainerStore trainer;
    await tester.runAsync(() async {
      aylin = await lab.phone('aylin');
      trainer = await trainerStore(part: VoicePart.bass);
    });
    await tester.pumpWidget(
      app(aylin, const HomeShell(), trainer: trainer, liveAudio: true),
    );
    await settle(tester);
    await tap(tester, key('choir_tab_exercises'));
    await tap(tester, key('choir_ex_lib_warmup'));
    expect(
      tester.widget<WarmUpScreen>(find.byType(WarmUpScreen)).part,
      VoicePart.alto,
    );
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await tap(tester, key('choir_ex_koro_melody_echo'));
    expect(
      tester.widget<MelodyEchoScreen>(find.byType(MelodyEchoScreen)).part,
      VoicePart.alto,
    );
  });

  testWidgets('the conductor edits, closes, reopens and deletes', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
    });
    await tester.pumpWidget(
      app(
        sef,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AssignmentScreen(assignmentId: 'a1'),
              ),
            ),
            child: const Text('aç'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('aç'));
    await tap(tester, find.text('Ödev bilgileri'));
    await tap(tester, key('assignment_edit'));
    await tester.enterText(key('assignment_title'), 'Yeni başlık');
    await tap(tester, key('assignment_publish'));
    expect(lab.work.assignments.single.title, 'Yeni başlık');
    expect(lab.work.assignments.single.pieces.map((p) => p.id), ['p1', 'p2']);

    await tap(tester, key('assignment_close'));
    await tap(tester, find.text('Ödevi kapat').last);
    expect(lab.work.assignments.single.isClosed, isTrue);
    expect(find.text('Kapalı'), findsOneWidget);
    await tap(tester, key('assignment_close'));
    expect(lab.work.assignments.single.isClosed, isFalse);

    await tap(tester, key('assignment_delete'));
    await tap(tester, find.text('Sil').last);
    expect(lab.work.assignments, isEmpty);
    expect(find.text('aç'), findsOneWidget);
  });

  testWidgets('a piece with takes opens with only its name to change', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      final a = lab.assignment();
      await sef.publish(a);
      final ece = await lab.phone('ece');
      await ece.markSent(await lab.draft(ece, a));
      await sef.syncOnline(lab.choirId);
    });
    await tester.pumpWidget(
      app(
        sef,
        AssignmentEditor(
          choir: sef.choir(lab.choirId)!,
          assignment: sef.assignments.single,
        ),
      ),
    );
    await settle(tester);
    expect(key('remove_piece_p1'), findsNothing);
    expect(key('remove_piece_p2'), findsOneWidget);
    await tap(tester, key('edit_piece_p1'));
    expect(key('piece_locked'), findsOneWidget);
    expect(key('piece_from'), findsNothing);
    await tester.enterText(key('piece_title'), 'Gloria (Vivaldi)');
    await tester.pump();
    await tap(tester, key('piece_save'));
    await tap(tester, key('assignment_publish'));
    final piece = lab.work.assignments.single.pieces.first;
    expect((piece.id, piece.title), ('p1', 'Gloria (Vivaldi)'));
    expect(lab.work.submissions, hasLength(1));
  });

  testWidgets('an uploaded MIDI is used again without another upload', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef;
    late ReferenceAsset midi;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      final src = File('${lab.tmp.path}/gloria.mid')
        ..writeAsBytesSync([
          ...smf.header(tracks: 2),
          ...smf.track([(0, smf.tempo(120)), (0, smf.timeSig(4, 2))]),
          ...smf.track([
            (0, smf.name('Alto')),
            (0, smf.on(0, 60)),
            (480 * 4 * 8, smf.off(0, 60)),
          ]),
        ]);
      midi = await sef.addMidi(
        choir: sef.choir(lab.choirId)!,
        sourcePath: src.path,
        fileName: 'gloria.mid',
        rights: RightsDeclaration.publicDomain,
        trackParts: const {1: ChoirPart.alto},
      );
    });
    final uploads = lab.work.media.length;
    AssignmentPiece? made;
    await tester.pumpWidget(
      app(
        sef,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              made = await Navigator.of(context).push<AssignmentPiece>(
                MaterialPageRoute(
                  builder: (_) => PieceEditor(choir: sef.choir(lab.choirId)!),
                ),
              );
            },
            child: const Text('aç'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('aç'));
    await tap(tester, key('piece_reuse_midi'));
    await tap(tester, key('reuse_${midi.id}'));
    expect(key('piece_reused_map'), findsOneWidget);
    expect(find.textContaining('Alto'), findsWidgets);
    await tester.enterText(key('piece_from'), '98');
    await tester.enterText(key('piece_to'), '99');
    await tester.pump();
    await tap(tester, key('piece_save'));
    // Past the end of the file: refused, still here.
    expect(made, isNull);
    expect(find.byType(PieceEditor), findsOneWidget);
    // The message sits over the button for a moment.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.enterText(key('piece_from'), '1');
    await tester.enterText(key('piece_to'), '4');
    await tester.pump();
    await tap(tester, key('piece_save'));
    expect(made?.midiReferenceId, midi.id);
    expect(made?.toMeasure, 4);
    expect(lab.work.media.length, uploads);
    expect(sef.references, hasLength(1));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a closed assignment takes nothing new from a singer', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore ece;
    await tester.runAsync(() async {
      final sef = await lab.phone('sef');
      final a = lab.assignment();
      await sef.publish(a);
      ece = await lab.phone('ece');
      await lab.draft(ece, a);
      await sef.setAssignmentClosed(a, closed: true);
      await ece.syncOnline(lab.choirId);
    });
    await tester.pumpWidget(
      app(ece, const AssignmentScreen(assignmentId: 'a1')),
    );
    await settle(tester);
    expect(key('assignment_closed'), findsOneWidget);
    expect(find.text('Şefe gönder'), findsNothing);
    expect(find.text('Yeniden kaydet'), findsNothing);
    expect(find.text('Dinle'), findsWidgets);
  });
}
