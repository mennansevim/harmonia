// Visual tour for design review, not a regression gate. Sample data, fake
// audio; real fonts:
//   flutter test test/choir/choir_screenshot_tour_test.dart \
//     --dart-define=TOUR_DIR=/absolute/output/dir
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/assignment_editor.dart';
import 'package:resonia/choir/app/assignment_screen.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/choir_tab.dart';
import 'package:resonia/choir/app/library_screen.dart';
import 'package:resonia/choir/domain/range_result.dart';
import 'package:resonia/choir/domain/league.dart';
import 'package:resonia/choir/domain/event.dart';
import 'package:resonia/choir/app/range_board_screen.dart';
import 'package:resonia/choir/app/league_screen.dart';
import 'package:resonia/choir/app/festivals_screen.dart';
import 'package:resonia/choir/app/events_screen.dart';
import 'package:resonia/choir/app/practice_screen.dart';
import 'package:resonia/choir/app/review_screen.dart';
import 'package:resonia/choir/app/take_screen.dart';
import 'package:resonia/choir/audio/take_engine.dart';
import 'package:resonia/choir/audio/wav_io.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/resource.dart';
import 'package:resonia/choir/domain/submission.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/app/scope.dart';
import 'package:resonia/trainer/audio/trainer_audio.dart';
import 'package:resonia/trainer/home/home_shell.dart';
import 'package:resonia/trainer/state/trainer_store.dart';
import 'package:resonia/trainer/ui/kit.dart';

import '../support/tour_fonts.dart';

const _dir = String.fromEnvironment('TOUR_DIR');
final now = DateTime(2026, 10, 30, 18);

Uint8List smf() {
  final out = BytesBuilder();
  void chunk(String tag, List<int> body) {
    final n = body.length;
    out
      ..add(tag.codeUnits)
      ..add([n >> 24, (n >> 16) & 255, (n >> 8) & 255, n & 255])
      ..add(body);
  }

  List<int> track(String name, List<int> keys) => [
    0,
    0xFF,
    3,
    name.length,
    ...name.codeUnits,
    for (final k in keys) ...[0, 0x90, k, 100, 0x83, 0x60, 0x80, k, 0],
    0,
    0xFF,
    0x2F,
    0,
  ];

  chunk('MThd', [0, 1, 0, 5, 1, 0xE0]);
  chunk('MTrk', [0, 0xFF, 0x51, 3, 7, 0xA1, 0x20, 0, 0xFF, 0x2F, 0]);
  final rows = {
    'Soprano': [72, 74, 76, 77, 79, 77, 76, 74],
    'Alto': [67, 69, 67, 69, 72, 69, 67, 65],
    'Tenor': [64, 65, 64, 65, 67, 65, 64, 62],
    'Bas': [48, 50, 52, 53, 55, 53, 52, 50],
  };
  rows.forEach((name, keys) {
    chunk('MTrk', track(name, [for (var i = 0; i < 8; i++) ...keys]));
  });
  return out.toBytes();
}

class TourPlayer implements ChoirPlayer {
  static var position = Duration.zero;
  @override
  Stream<Duration> get positions => Stream.value(position);
  @override
  Stream<bool> get playingChanges => const Stream.empty();
  @override
  Future<Duration?> open(String path, {bool loop = false}) async =>
      const Duration(minutes: 1, seconds: 48);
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

class TourCapture implements TakeCapture {
  TourCapture(this.output);
  final AudioRouteKind Function() output;
  String? _path;
  @override
  Stream<TakeInterruption> get interruptions => const Stream.empty();
  @override
  Stream<double> get levelsDb => Stream.value(-14);
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<AudioRouteSnapshot> route() async =>
      AudioRouteSnapshot(input: AudioRouteKind.builtIn, output: output());
  @override
  Future<int> start({
    required String vocalPath,
    String? accompanimentPath,
  }) async {
    _path = vocalPath;
    return 80;
  }

  @override
  Future<void> stop() async =>
      File(_path!).writeAsBytesSync(encodeWav(Int16List(44100 * 12), 44100));
  @override
  Future<void> cancel() async {}
  @override
  Future<void> close() async {}
}

class TourFiles implements ChoirFiles {
  @override
  Future<PickedFile?> pick() async => null;
  @override
  Future<bool> share(String path, {Rect? origin}) async => true;
  @override
  Future<bool> open(String path) async => true;
}

void main() {
  testWidgets('choir screenshot tour', skip: _dir.isEmpty, (tester) async {
    await tester.runAsync(loadTourFonts);
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.reset);

    late final Directory tmp;
    late final ChoirStore singer, teacher, empty;
    late final Assignment work;
    late final AssignmentPiece gloria;
    var route = AudioRouteKind.wired;

    await tester.runAsync(() async {
      tmp = await Directory.systemTemp.createTemp('choir-tour-');
      Future<ChoirStore> device(String name, int seed) async {
        final dir = await Directory('${tmp.path}/$name').create();
        final store = ChoirStore(
          persistence: MemoryChoirPersistence(),
          mediaRoot: () async => dir,
          clock: () => now,
        );
        await store.load();
        return store;
      }

      teacher = await device('t', 1);
      singer = await device('s', 2);
      empty = await device('e', 3);
      await singer.setConsent();
      final midi = await File('${tmp.path}/g.mid').writeAsBytes(smf());
      final take = await File(
        '${tmp.path}/t.wav',
      ).writeAsBytes(encodeWav(Int16List(4410), 44100));
      final choir = await teacher.createChoir('Oda Korosu', 'Ayşe Hoca');
      final ref = await teacher.addMidi(
        choir: choir,
        sourcePath: midi.path,
        fileName: 'gloria.mid',
        rights: RightsDeclaration.ownRecording,
        trackParts: const {
          1: ChoirPart.soprano,
          2: ChoirPart.alto,
          3: ChoirPart.tenor,
          4: ChoirPart.bass,
        },
      );
      gloria = AssignmentPiece(
        id: 'p1',
        title: 'Gloria',
        mode: PieceMode.solfege,
        fromMeasure: 12,
        toMeasure: 30,
        withAccompaniment: true,
        midiReferenceId: ref.id,
      );
      work = Assignment(
        id: 'a1',
        choirId: choir.id,
        title: 'Kasım 1. hafta',
        parts: const [ChoirPart.alto, ChoirPart.bass],
        pieces: [
          gloria,
          AssignmentPiece(
            id: 'p2',
            title: 'Kyrie',
            mode: PieceMode.lyrics,
            sectionNote: 'B harfinden sona',
          ),
        ],
        createdAt: now.toUtc(),
        note: 'Nefes yerlerine dikkat edin.',
        dueAt: DateTime(2026, 11, 2, 23, 59).toUtc(),
        maxRecordingSeconds: 600,
      );
      await teacher.publish(work);
      await teacher.addResource(
        ChoirResource(
          id: 'r1',
          choirId: choir.id,
          kind: ResourceKind.rehearsalRecording,
          title: 'Prova: Gloria ilk bölüm',
          authorId: teacher.myId,
          createdAt: now.toUtc(),
          fileId: await teacher.addMedia(take.path, 'prova.wav'),
          fileName: 'prova.wav',
          rehearsalOn: DateTime(2026, 10, 28),
        ),
      );
      await teacher.addResource(
        ChoirResource(
          id: 'r2',
          choirId: choir.id,
          kind: ResourceKind.score,
          title: 'Gloria nota',
          authorId: teacher.myId,
          createdAt: now.toUtc(),
          fileId: await teacher.addMedia(take.path, 'gloria.pdf'),
          fileName: 'gloria.pdf',
        ),
      );
      await teacher.addResource(
        ChoirResource(
          id: 'r3',
          choirId: choir.id,
          kind: ResourceKind.note,
          title: 'Ders notu',
          authorId: teacher.myId,
          createdAt: now.toUtc(),
          text: 'Altolar 18. ölçüde nefes almasın.',
        ),
      );
      final teacherBundles = ChoirBundles(teacher, () async => tmp);
      final singerBundles = ChoirBundles(singer, () async => tmp);
      final preview = (await singerBundles.open(
        await teacherBundles.exportChoir(choir),
      )).preview!;
      await singerBundles.join(
        preview,
        displayName: 'Mert',
        part: ChoirPart.alto,
      );
      final draft = await singer.keepTake(
        assignment: work,
        piece: gloria,
        sourcePath: take.path,
        fileName: 'take.wav',
        durationMs: 108000,
        kind: TakeKind.accompaniedMix,
      );
      final sent = await singer.markSent(draft);
      await teacherBundles.open(await singerBundles.exportSubmission(sent));
      final voice = await teacher.addMedia(take.path, 'not.wav');
      final reviewed = await teacher.review(
        submission: teacher.reviewQueue(choir.id).single,
        outcome: ReviewOutcome.revisionRequested,
        text: '18. ölçüde nefes kaçıyor, cümleyi bağla. Girişler çok iyi.',
        tags: const [FeedbackTag.breathLeak, FeedbackTag.entry],
        marks: [
          FeedbackMark(atMs: 32400, tag: FeedbackTag.breathLeak),
          FeedbackMark(atMs: 71000, tag: FeedbackTag.pitch),
        ],
        voiceNoteId: voice,
      );
      await singerBundles.open(await teacherBundles.exportFeedback(reviewed));
      // A fresh take for the conductor's queue scene.
      teacher.submissions
        ..clear()
        ..add(
          Submission.fromJson({
            ...reviewed.toJson(),
            'status': 'submitted',
            'listenedAt': null,
            'feedback': <Object?>[],
          }),
        );
    });

    final boundary = GlobalKey();
    var n = 0;

    Widget app(ChoirStore store, Widget home) => RepaintBoundary(
      key: boundary,
      child: ChoirScope(
        store: store,
        bundles: ChoirBundles(store, () async => tmp),
        files: TourFiles(),
        newPlayer: TourPlayer.new,
        newCapture: () => TourCapture(() => route),
        workDirectory: () async => tmp,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: trainerTheme(),
          locale: const Locale('tr'),
          supportedLocales: const [Locale('en'), Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: home,
        ),
      ),
    );

    Future<void> settle([int ms = 800]) async {
      for (var i = 0; i < ms ~/ 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> shot(String name) async {
      await settle();
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1.5);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$_dir/${(++n).toString().padLeft(2, '0')}_$name.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    Future<void> shotLong(String name) async {
      await shot(name);
      for (var part = 2; part <= 4; part++) {
        final lists = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .hitTestable();
        if (lists.evaluate().isEmpty) return;
        final pos = tester.state<ScrollableState>(lists.last).position;
        if (pos.pixels >= pos.maxScrollExtent - 4) return;
        pos.jumpTo(
          (pos.pixels + pos.viewportDimension * 0.8).clamp(
            0,
            pos.maxScrollExtent,
          ),
        );
        await shot('$name-$part');
      }
    }

    Future<void> show(ChoirStore store, Widget home, String name) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(store, home));
      await settle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await shot(name);
    }

    final trainer = TrainerStore(MemoryTrainerPersistence());
    await tester.runAsync(trainer.load);
    trainer.answers['role'] = 'singer';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      TrainerScope(
        store: trainer,
        audio: TrainerAudio(),
        liveAudio: false,
        child: app(singer, const HomeShell()),
      ),
    );
    await shot('bugun_son_tarih');
    // The mode switch is no longer on Today: open the choir mode directly,
    // as the conductor part below does.
    trainer.appMode = 'choir';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      TrainerScope(
        store: trainer,
        audio: TrainerAudio(),
        liveAudio: false,
        child: app(singer, const HomeShell()),
      ),
    );
    await shot('koro_sekmesi');
    await tester.tap(find.byKey(const Key('choir_tab_exercises')));
    await shotLong('korist_sekme_egzersiz');

    await show(empty, const Scaffold(body: ChoirTab()), 'koro_ilk_acilis');
    final choirId = singer.choirs.single.id;
    await show(singer, ChoirScreen(choirId: choirId), 'korist_koro');
    await show(
      singer,
      const AssignmentScreen(assignmentId: 'a1'),
      'korist_odev',
    );
    await tester.scrollUntilVisible(
      find.text('Kyrie'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kyrie'));
    await shot('korist_eser');
    await show(
      singer,
      PracticeScreen(
        piece: gloria,
        part: ChoirPart.alto,
        crumb: 'Oda Korosu / Çalış',
        onReady: () {},
      ),
      'korist_midi_calisma',
    );

    final fresh = singer.submissions.toList();
    singer.submissions.clear();
    await show(
      singer,
      TakeScreen(assignment: work, piece: gloria),
      'kayit_kulaklik_hazir',
    );
    route = AudioRouteKind.builtIn;
    await show(
      singer,
      TakeScreen(assignment: work, piece: gloria),
      'kayit_hoparlor_engeli',
    );
    route = AudioRouteKind.bluetooth;
    await show(
      singer,
      TakeScreen(assignment: work, piece: gloria),
      'kayit_bluetooth_uyarisi',
    );
    route = AudioRouteKind.wired;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(singer, TakeScreen(assignment: work, piece: gloria)),
    );
    await settle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('take_start')));
      await tester.pump();
      await Future<void>.delayed(const Duration(seconds: 3));
    });
    await shot('kayit_suruyor');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('take_stop')));
      await tester.pump();
      await Future<void>.delayed(const Duration(seconds: 3));
    });
    await shot('kayit_hizalama');
    singer.submissions.addAll(fresh);

    await show(teacher, ChoirScreen(choirId: choirId), 'sef_koro');
    await show(
      teacher,
      const AssignmentScreen(assignmentId: 'a1'),
      'sef_odev_takip',
    );
    await show(
      teacher,
      AssignmentEditor(choir: teacher.choirs.single),
      'sef_yeni_odev',
    );
    await show(
      teacher,
      PieceEditor(choir: teacher.choirs.single),
      'sef_eser_ekle',
    );
    TourPlayer.position = const Duration(seconds: 32, milliseconds: 400);
    await show(
      teacher,
      ReviewScreen(submissionId: teacher.submissions.single.id),
      'sef_dinleme',
    );
    await tester.tap(find.byKey(const Key('review_add_mark')));
    await shot('sef_not_ekle');
    await tester.tap(find.byKey(const Key('mark_breathLeak')));
    await shot('sef_dinleme_isaret');
    await tester.tap(find.byKey(const Key('review_comment')));
    await tester.enterText(
      find.byKey(const Key('review_comment')),
      'Girişler çok iyi.',
    );
    await tester.ensureVisible(find.byKey(const Key('review_send')));
    await tester.tap(find.byKey(const Key('review_send')));
    await shot('sef_karar');
    await show(singer, LibraryScreen(choirId: choirId), 'kaynaklar');

    // ---- STRAT-03: choir mode, range board, league, calendar, festivals.

    // A full choir for the boards: five more singers.
    final cid = teacher.choirs.single.id;
    final singers = [
      ('ece', 'Ece', ChoirPart.soprano),
      ('zeynep', 'Zeynep', ChoirPart.soprano),
      ('aylin', 'Aylin', ChoirPart.alto),
      ('deniz', 'Deniz', ChoirPart.tenor),
      ('kerem', 'Kerem', ChoirPart.tenor),
      ('bora', 'Bora', ChoirPart.bass),
      ('tolga', 'Tolga', ChoirPart.bass),
    ];
    for (final (id, name, part) in singers) {
      teacher.members.add(
        ChoirMember(
          userId: id,
          choirId: cid,
          displayName: name,
          role: ChoirRole.singer,
          part: part,
          joinedAt: now.toUtc(),
        ),
      );
    }
    final ranges = {
      'ece': (60, 84, 82),
      'zeynep': (62, 81, 74),
      'aylin': (53, 74, 79),
      'deniz': (48, 69, 71),
      'kerem': (47, 72, 66),
      'bora': (38, 62, 77),
      'tolga': (40, 60, 69),
    };
    ranges.forEach((id, r) {
      teacher.ranges.add(
        SharedRange(
          choirId: cid,
          memberId: id,
          lowMidi: r.$1,
          highMidi: r.$2,
          matchScore: r.$3,
          modelVersion: 'match-1',
          measuredAt: now.toUtc(),
        ),
      );
    });
    teacher.leagues[cid] = ChoirLeague(
      choirId: cid,
      enabled: true,
      goalDays: 40,
    );
    final week = weekStartOf(now);
    final days = {
      'ece': (5, 82),
      'zeynep': (4, 90),
      'aylin': (6, 71),
      'deniz': (3, 65),
      'kerem': (3, 80),
      'bora': (2, null),
      'tolga': (4, 76),
    };
    days.forEach((id, d) {
      teacher.weeks.add(
        PracticeWeek(
          choirId: cid,
          memberId: id,
          weekStart: week,
          days: d.$1,
          accuracy: d.$2,
        ),
      );
    });
    teacher.events.addAll([
      ChoirEvent(
        id: 'e1',
        choirId: cid,
        kind: EventKind.rehearsal,
        title: 'Salı provası',
        startsAt: now.add(const Duration(days: 1)).toUtc(),
        createdAt: now.toUtc(),
        place: 'Büyük salon',
        note: 'Gloria ve Kyrie',
      ),
      ChoirEvent(
        id: 'e2',
        choirId: cid,
        kind: EventKind.concert,
        title: 'Yıl sonu konseri',
        startsAt: now.add(const Duration(days: 40)).toUtc(),
        createdAt: now.toUtc(),
        place: 'CRR Konser Salonu',
      ),
    ]);

    // The conductor in the choir mode, tab by tab.
    final conductorTrainer = TrainerStore(MemoryTrainerPersistence());
    await tester.runAsync(conductorTrainer.load);
    conductorTrainer
      ..answers['role'] = 'conductor'
      ..appMode = 'choir';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      TrainerScope(
        store: conductorTrainer,
        audio: TrainerAudio(),
        liveAudio: false,
        child: app(teacher, const HomeShell()),
      ),
    );
    await settle();
    await shotLong('sef_koro_modu');
    for (final (k, name) in [
      ('choir_tab_work', 'sef_sekme_odevler'),
      ('choir_tab_listen', 'sef_sekme_dinleme'),
      ('choir_tab_calendar', 'sef_sekme_takvim'),
      ('choir_tab_members', 'sef_sekme_uyeler'),
    ]) {
      await tester.tap(find.byKey(Key(k)));
      await settle();
      await shotLong(name);
    }
    // The mode switch lives on the choir's first tab only.
    await tester.tap(find.byKey(const Key('choir_tab_home')));
    await settle();
    await tester.tap(find.byKey(const Key('mode_voice')));
    await settle();
    await shot('ses_modu_gecis');

    await show(teacher, const EventScreen(eventId: 'e1'), 'etkinlik_prova');
    await show(teacher, RangeBoardScreen(choirId: cid), 'aralik_siralamasi');
    await tester.scrollUntilVisible(
      find.byKey(const Key('range_badge_soprano_cleanest')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await shot('aralik_rozetleri');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(teacher, RangeBoardScreen(choirId: cid)));
    await settle();
    await tester.tap(find.byKey(const Key('range_sort_width')));
    await shot('aralik_genislik');
    await tester.tap(find.byKey(const Key('range_part_soprano')));
    await shot('aralik_soprano');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(teacher, LeagueScreen(choirId: cid)));
    await settle();
    await shotLong('koro_ligi');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(empty, FestivalsScreen(now: now)));
    await settle();
    await shotLong('festivaller');
    for (final e in find.byType(Scrollable).evaluate()) {
      final st = (e as StatefulElement).state as ScrollableState;
      st.position.jumpTo(0);
    }
    await settle();
    await tester.tap(find.byKey(const Key('festival_region_turkey')));
    await shotLong('festivaller_turkiye');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => tmp.delete(recursive: true));
  });
}
