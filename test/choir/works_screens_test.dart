// KORO-REF-01 F2 on screen: works out of old assignments, a work in a new
// assignment, the work page and the hard-spot loop.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/app/assignment_editor.dart';
import 'package:resonia/choir/app/choir_scope.dart';
import 'package:resonia/choir/app/choir_screen.dart';
import 'package:resonia/choir/app/piece_audio.dart';
import 'package:resonia/choir/app/practice_screen.dart';
import 'package:resonia/choir/app/work_suggestions_screen.dart';
import 'package:resonia/choir/app/works_screen.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/part_ladder.dart';
import 'package:resonia/choir/domain/work.dart';
import 'package:resonia/choir/midi/part_renderer.dart';
import 'package:resonia/domain/audio/capture_quality.dart';
import 'package:resonia/trainer/ui/kit.dart';

import 'choir_screens_test.dart' show FakeCapture, FakeFiles, FakePlayer;
import 'support/choir_lab.dart';
import 'support/midi_file.dart';

class _Player extends FakePlayer {
  static final loops = <bool>[];
  @override
  Future<Duration?> open(String path, {bool loop = false}) {
    loops.add(loop);
    return super.open(path, loop: loop);
  }
}

class _Files extends FakeFiles {
  _Files(this.path);
  final String path;
  @override
  Future<PickedFile?> pick() async => PickedFile(path, path.split('/').last);
}

void main() {
  late ChoirLab lab;
  setUp(() async {
    lab = await ChoirLab.open();
    lab.work.migrated = true;
    _Player.loops.clear();
  });
  tearDown(() => lab.close());

  Widget app(ChoirStore store, Widget home, {ChoirFiles? files}) => ChoirScope(
    store: store,
    bundles: ChoirBundles(store, () async => lab.tmp),
    files: files ?? FakeFiles(),
    newPlayer: _Player.new,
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

  Future<void> settle(WidgetTester tester, [int turns = 12]) async {
    for (var i = 0; i < turns; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(Key(k));
  Future<void> tap(WidgetTester tester, Finder f, [int turns = 12]) async {
    // Long pages build their rows on the way down.
    for (var i = 0; i < 20 && f.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle(tester, turns);
  }

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 3900);
    addTearDown(tester.view.reset);
  }

  Future<String> midi(ChoirStore sef, {int bars = 4}) async {
    final f = File('${lab.tmp.path}/gloria.mid')
      ..writeAsBytesSync(fourBarSatb(bars: bars));
    return (await sef.addMidi(
      choir: sef.choir(lab.choirId)!,
      sourcePath: f.path,
      fileName: 'gloria.mid',
      rights: RightsDeclaration.publicDomain,
      trackParts: const {1: ChoirPart.soprano, 2: ChoirPart.alto},
    )).id;
  }

  AssignmentPiece piece(
    String id,
    String title, {
    String? midi,
    int? from,
    int? to,
    String? work,
  }) => AssignmentPiece(
    id: id,
    title: title,
    mode: PieceMode.lyrics,
    midiReferenceId: midi,
    fromMeasure: from,
    toMeasure: to,
    workId: work,
  );

  testWidgets('old assignments become works after a look over', (tester) async {
    tall(tester);
    late ChoirStore sef;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      await sef.publish(
        lab.assignment(
          id: 'a1',
          pieces: [piece('p1', 'Gloria'), piece('p2', 'Kyrie')],
        ),
      );
      await sef.publish(
        lab.assignment(id: 'a2', pieces: [piece('p1', 'Gloria (Vivaldi)')]),
      );
    });
    await tester.pumpWidget(app(sef, ChoirScreen(choirId: lab.choirId)));
    await settle(tester);
    await tap(tester, key('choir_works'));
    expect(find.text('3 eser bulundu'), findsOneWidget);
    await tap(tester, key('works_found'));

    // One work under two names; the other is left for later.
    await tap(tester, key('group_0'));
    await tester.enterText(key('work_composer'), 'Vivaldi');
    await tap(tester, key('group_merge_0'));
    expect(find.text('2 eser bulundu'), findsOneWidget);
    await tap(tester, key('group_on_1'));
    expect(lab.work.works, isEmpty, reason: 'nothing before the button');
    await tap(tester, key('works_link'));

    final w = lab.work.works.single;
    expect((w.title, w.composer), ('Gloria', 'Vivaldi'));
    expect([
      for (final a in lab.work.assignments)
        for (final p in a.pieces) p.workId,
    ], unorderedEquals([w.id, null, w.id]));
    expect(find.byType(WorksScreen), findsOneWidget);
    expect(find.text('1 eser bulundu'), findsOneWidget);
    expect(key('work_${w.id}'), findsOneWidget);
  });

  testWidgets('works that ended up together are split', (tester) async {
    tall(tester);
    late ChoirStore sef;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      for (final id in ['a1', 'a2']) {
        await sef.publish(
          lab.assignment(id: id, pieces: [piece('p1', 'Gloria')]),
        );
      }
    });
    await tester.pumpWidget(
      app(sef, WorkSuggestionsScreen(choirId: lab.choirId)),
    );
    await settle(tester);
    await tap(tester, key('group_0'));
    await tap(tester, key('group_split_1'));
    await tap(tester, key('works_link'));
    expect(lab.work.works, hasLength(2));
    expect(
      {for (final w in lab.work.works) w.folder},
      {'Gloria', 'Gloria (2)'},
    );
  });

  testWidgets('a work brings its MIDI into a new assignment', (tester) async {
    tall(tester);
    late ChoirStore sef;
    late Work w;
    late String file;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      file = await midi(sef);
      w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
        voicing: 'SSAA',
        midiIds: [file],
      );
    });
    final uploads = lab.remotes['sef']!.uploads.length;
    await tester.pumpWidget(
      app(sef, AssignmentEditor(choir: sef.choir(lab.choirId)!)),
    );
    await settle(tester);
    await tester.enterText(key('assignment_title'), 'Hafta 2');
    await tap(tester, key('assignment_add_piece'));
    await tap(tester, key('piece_pick_work'));
    await tap(tester, key('pick_work_${w.id}'));
    expect(find.text('gloria.mid'), findsOneWidget);
    await tester.enterText(key('piece_from'), '2');
    await tester.enterText(key('piece_to'), '3');
    await tap(tester, key('piece_save'));
    await tap(tester, key('assignment_publish'));
    final p = lab.work.assignments.single.pieces.single;
    expect(
      (p.workId, p.midiReferenceId, p.title, p.voicing),
      (w.id, file, 'Gloria', 'SSAA'),
    );
    expect(lab.remotes['sef']!.uploads.length, uploads);
  });

  testWidgets('another work does not take the file of the one before', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef;
    late Work gloria, kyrie;
    late String file;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      file = await midi(sef);
      gloria = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
        midiIds: [file],
      );
      kyrie = await sef.workRepo.create(choirId: lab.choirId, title: 'Kyrie');
    });
    await tester.pumpWidget(
      app(sef, AssignmentEditor(choir: sef.choir(lab.choirId)!)),
    );
    await settle(tester);
    await tester.enterText(key('assignment_title'), 'Hafta 2');
    await tap(tester, key('assignment_add_piece'));
    await tap(tester, key('piece_pick_work'));
    await tap(tester, key('pick_work_${gloria.id}'));
    expect(find.text('gloria.mid'), findsOneWidget);
    await tap(tester, key('piece_pick_work'));
    await tap(tester, key('pick_work_${kyrie.id}'));
    expect(find.text('gloria.mid'), findsNothing);
    await tap(tester, key('piece_save'));
    await tap(tester, key('assignment_publish'));
    final p = lab.work.assignments.single.pieces.single;
    expect((p.workId, p.midiReferenceId, p.title), (kyrie.id, null, 'Kyrie'));
    expect(sef.workRepo.work(kyrie.id)!.midiIds, isEmpty);
    expect(sef.workRepo.work(gloria.id)!.midiIds, [file]);
  });

  testWidgets('a MIDI uploaded with an assignment stays with the work', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef;
    late Work w;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      w = await sef.workRepo.create(choirId: lab.choirId, title: 'Gloria');
      File('${lab.tmp.path}/yeni.mid').writeAsBytesSync(fourBarSatb());
    });
    await tester.pumpWidget(
      app(
        sef,
        PieceEditor(choir: sef.choir(lab.choirId)!),
        files: _Files('${lab.tmp.path}/yeni.mid'),
      ),
    );
    await settle(tester);
    await tap(tester, key('piece_pick_work'));
    await tap(tester, key('pick_work_${w.id}'));
    await tap(tester, key('piece_pick_midi'));
    await tap(tester, key('rights_publicDomain'));
    await tap(tester, key('piece_save'));
    expect(lab.work.works.single.midiIds, hasLength(1));
    expect(lab.remotes['sef']!.uploads.last.$2, 'Gloria');
  });

  testWidgets('a piece with takes keeps its work when renamed', (tester) async {
    tall(tester);
    late ChoirStore sef;
    late Work w;
    late Assignment a;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      w = await sef.workRepo.create(choirId: lab.choirId, title: 'Gloria');
      a = lab.assignment(pieces: [piece('p1', 'Gloria', work: w.id)]);
      await sef.publish(a);
      final ece = await lab.phone('ece');
      await ece.markSent(await lab.draft(ece, a));
      await sef.syncOnline(lab.choirId);
    });
    await tester.pumpWidget(
      app(sef, AssignmentEditor(choir: sef.choir(lab.choirId)!, assignment: a)),
    );
    await settle(tester);
    await tap(tester, key('edit_piece_p1'));
    expect(key('piece_pick_work'), findsNothing);
    await tester.enterText(key('piece_title'), 'Gloria RV 589');
    await tap(tester, key('piece_save'));
    await tap(tester, key('assignment_publish'));
    final p = lab.work.assignments.single.pieces.single;
    expect((p.id, p.title, p.workId), ('p1', 'Gloria RV 589', w.id));
  });

  testWidgets('a singer reads the work page; the conductor also edits', (
    tester,
  ) async {
    tall(tester);
    late ChoirStore sef, ece;
    late Work w;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
        composer: 'Vivaldi',
        midiIds: [await midi(sef)],
      );
      await sef.publish(
        lab.assignment(
          id: 'a1',
          pieces: [piece('p1', 'Gloria', work: w.id)],
        ),
      );
      await sef.publish(
        lab.assignment(
          id: 'a2',
          parts: [ChoirPart.alto],
          pieces: [piece('p1', 'Gloria', work: w.id)],
        ),
      );
      ece = await lab.phone('ece');
    });
    await tester.pumpWidget(app(ece, ChoirScreen(choirId: lab.choirId)));
    await settle(tester);
    await tap(tester, key('choir_works'));
    expect(key('work_new'), findsNothing);
    expect(find.text('Vivaldi · SATB · 1 ödev'), findsOneWidget);
    await tap(tester, key('work_${w.id}'));
    expect(key('work_assignment_a1'), findsOneWidget);
    expect(key('work_assignment_a2'), findsNothing, reason: 'altos only');
    expect(key('work_edit'), findsNothing);
    await tap(tester, key('work_midi_${w.midiIds.single}'));
    expect(find.byType(PracticeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(sef, WorkScreen(workId: w.id)));
    await settle(tester);
    expect(key('work_assignment_a2'), findsOneWidget);
    expect(key('work_delete'), findsNothing, reason: 'in use');
    await tap(tester, key('work_edit'));
    expect(find.textContaining('klasörü "Gloria"'), findsOneWidget);
    await tester.enterText(key('work_title'), 'Gloria RV 589');
    await tap(tester, key('work_save'));
    expect(lab.work.works.single.title, 'Gloria RV 589');
    expect(lab.work.works.single.folder, 'Gloria');
  });

  testWidgets('a server without works shows nothing new', (tester) async {
    tall(tester);
    lab.work.migrated = false;
    late ChoirStore sef;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
    });
    await tester.pumpWidget(app(sef, ChoirScreen(choirId: lab.choirId)));
    await settle(tester);
    expect(key('choir_library'), findsOneWidget);
    expect(key('choir_works'), findsNothing);
    await tester.pumpWidget(app(sef, PieceEditor(choir: sef.choirs.single)));
    await settle(tester);
    expect(key('piece_pick_work'), findsNothing);
  });

  group('hard spot', () {
    testWidgets('loops 2 to 4 bars inside the passage, without a step', (
      tester,
    ) async {
      tall(tester);
      late ChoirStore ece;
      late Assignment a;
      await tester.runAsync(() async {
        final sef = await lab.phone('sef');
        a = lab.assignment(
          pieces: [
            piece(
              'p1',
              'Gloria',
              midi: await midi(sef, bars: 12),
              from: 5,
              to: 9,
            ),
          ],
        );
        await sef.publish(a);
        ece = await lab.phone('ece');
      });
      await tester.pumpWidget(
        app(
          ece,
          PracticeScreen(
            piece: a.pieces.single,
            part: ChoirPart.soprano,
            assignmentId: a.id,
          ),
        ),
      );
      await settle(tester, 30);
      await tap(tester, key('practice_spot_switch'));
      expect(find.text('Ölçü 5–6'), findsOneWidget);
      await tap(tester, key('practice_spot_4'));
      expect(find.text('Ölçü 5–8'), findsOneWidget);
      await tap(tester, key('practice_spot_later'));
      expect(find.text('Ölçü 6–9'), findsOneWidget);
      expect(
        tester.widget<IconButton>(key('practice_spot_later')).onPressed,
        isNull,
        reason: 'the passage ends at 9',
      );

      await tap(tester, key('practice_step_alone'));
      await tap(tester, key('practice_play'), 60);
      expect(_Player.loops, [true]);
      expect(ece.ladderStep(a.id, 'p1'), isNull);

      // The whole passage again: it plays once and counts.
      await tap(tester, key('practice_spot_switch'));
      await tap(tester, key('practice_play'), 60);
      expect(_Player.loops, [true, false]);
      expect(ece.ladderStep(a.id, 'p1'), PartStep.alone);
    });

    testWidgets('is not offered for a single bar', (tester) async {
      tall(tester);
      late ChoirStore ece;
      late AssignmentPiece p;
      await tester.runAsync(() async {
        final sef = await lab.phone('sef');
        p = piece('p1', 'Gloria', midi: await midi(sef), from: 2, to: 2);
        await sef.publish(lab.assignment(pieces: [p]));
        ece = await lab.phone('ece');
      });
      await tester.pumpWidget(
        app(ece, PracticeScreen(piece: p, part: ChoirPart.soprano)),
      );
      await settle(tester, 30);
      expect(key('practice_spot'), findsNothing);
    });

    test(
      'a note held into the loop is heard; the passage is as before',
      () async {
        final sef = await lab.phone('sef');
        final p = piece('p1', 'Gloria', midi: await midi(sef));
        const mix = PartMix(ownPart: ChoirPart.soprano, othersGain: 0);
        // Bars 3-4: the soprano's note from bar 2 lasts through bar 3.
        final loop = await renderPiece(
          store: sef,
          piece: p,
          mix: mix,
          bars: (3, 4),
        );
        final passage = await renderPiece(
          store: sef,
          piece: piece('p1', 'Gloria', midi: p.midiReferenceId, from: 3, to: 4),
          mix: mix,
        );
        int peak(RenderedPart r) => r.samples
            .take(r.sampleRateHz)
            .fold(0, (m, v) => v.abs() > m ? v.abs() : m);
        expect(peak(loop), greaterThan(5000));
        expect(peak(passage), 0);
        expect(loop.samples.length, passage.samples.length);
        expect(await barsOfPiece(sef, p), (1, 4));
      },
    );
  });

  testWidgets('fits a small phone with large text', (tester) async {
    late ChoirStore sef, ece;
    late Work w;
    late Assignment a;
    await tester.runAsync(() async {
      sef = await lab.phone('sef');
      final file = await midi(sef);
      w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Magnificat anima mea Dominum',
        composer: 'Johann Sebastian Bach',
        midiIds: [file],
      );
      a = lab.assignment(
        pieces: [
          piece('p1', w.title, midi: file, work: w.id),
          piece('p2', 'Bir ilkbahar sabahı güneşle uyandın mı hiç'),
          piece('p3', 'Kyrie'),
        ],
      );
      await sef.publish(a);
      ece = await lab.phone('ece');
    });
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (store, screen) in <(ChoirStore, Widget)>[
      (sef, WorksScreen(choirId: lab.choirId)),
      (sef, WorkScreen(workId: w.id)),
      (sef, WorkEditor(choir: sef.choirs.single, work: w)),
      (sef, WorkSuggestionsScreen(choirId: lab.choirId)),
      (sef, PieceEditor(choir: sef.choirs.single, piece: a.pieces.first)),
      (ece, PracticeScreen(piece: a.pieces.first, part: ChoirPart.soprano)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(store, screen));
      await settle(tester, 30);
      if (screen is PracticeScreen) {
        await tap(tester, key('practice_spot_switch'));
      }
      if (screen is WorkSuggestionsScreen) {
        await tap(tester, key('group_0'));
      }
      expect(tester.takeException(), isNull, reason: '$screen');
    }
  });
}
