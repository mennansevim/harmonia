// KORO-REF-01 F2: works, their suggestion from old assignments, the practice
// step that follows a passage, the package and the online mirror.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/data/choir_bundle.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/part_ladder.dart';
import 'package:resonia/choir/domain/work.dart';
import 'package:resonia/choir/online/choir_backend.dart';

import 'support/choir_lab.dart';
import 'support/midi_file.dart';

AssignmentPiece _piece(
  String id,
  String title, {
  int? from,
  int? to,
  String note = '',
  String? work,
  String? midi,
}) => AssignmentPiece(
  id: id,
  title: title,
  mode: PieceMode.lyrics,
  fromMeasure: from,
  toMeasure: to,
  sectionNote: note,
  workId: work,
  midiReferenceId: midi,
);

Assignment _task(String id, List<AssignmentPiece> pieces, {int day = 1}) =>
    Assignment(
      id: id,
      choirId: 'c1',
      title: 'Ödev $id',
      parts: ChoirPart.values,
      pieces: pieces,
      createdAt: DateTime.utc(2026, 12, day),
    );

void main() {
  group('works from old assignments', () {
    test('pieces are grouped by title, whatever the case or spaces', () {
      final groups = suggestWorks([
        _task('a2', [_piece('p1', 'gloria ', midi: 'm2')], day: 2),
        _task('a1', [
          _piece('p1', 'GLORIA', midi: 'm1'),
          _piece('p2', 'Kyrie'),
        ]),
        _task('a3', [_piece('p1', 'Credo', work: 'w1')]),
      ], const []);
      expect([for (final g in groups) g.title], ['gloria', 'Kyrie']);
      expect([for (final (a, _) in groups.first.pieces) a.id], ['a1', 'a2']);
      expect(groups.first.midiIds, ['m1', 'm2']);
    });

    test('a title a work already has joins that work', () {
      final work = Work(
        id: 'w1',
        choirId: 'c1',
        title: 'İstanbul',
        folder: 'İstanbul',
        composer: 'Anonim',
        createdAt: DateTime.utc(2026, 12),
      );
      final g = suggestWorks(
        [
          _task('a1', [_piece('p1', 'istanbul')]),
        ],
        [work],
      ).single;
      expect(g.existing, work);
      expect(g.title, 'İstanbul');
      expect(g.composer, 'Anonim');
    });

    test('groups are merged and split by hand', () {
      final [a, b] = suggestWorks([
        _task('a1', [_piece('p1', 'Gloria')]),
        _task('a2', [_piece('p1', 'Gloria Vivaldi')], day: 2),
      ], const []);
      final both = a.merged(b);
      expect(both.title, 'Gloria');
      expect(both.pieces, hasLength(2));
      final (rest, one) = both.split(1);
      expect(rest.pieces.single.$1.id, 'a1');
      expect(one.title, 'Gloria Vivaldi');
    });

    test('two works never share a folder', () {
      expect(freeFolder('Gloria', '', const []), 'Gloria');
      expect(freeFolder('Gloria', 'Vivaldi', ['gloria']), 'Gloria (Vivaldi)');
      expect(freeFolder('Gloria', '', ['Gloria', 'Gloria (2)']), 'Gloria (3)');
      expect(freeFolder(' a/b:  c ', '', const []), 'a b c');
      expect(freeFolder('///', '', const []), 'Adsız eser');
      final long = freeFolder('x' * 120, 'y' * 120, ['x' * 80]);
      expect(long.length, lessThanOrEqualTo(80));
      expect(long, isNot('x' * 80));
    });
  });

  group('practice follows the passage', () {
    test('its key is the work and the measures', () {
      expect(
        passageKey(_piece('p', 'G', work: 'w1', from: 5, to: 8)),
        'work:w1/5-8',
      );
      expect(passageKey(_piece('p', 'G', work: 'w1')), 'work:w1/all');
      expect(passageKey(_piece('p', 'G', from: 5, to: 8)), isNull);
      expect(
        passageKey(_piece('p', 'G', work: 'w1', note: 'B harfinden')),
        isNull,
        reason: 'words cannot be compared safely',
      );
    });

    late Directory tmp;
    late ChoirStore store;
    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('works');
      store = ChoirStore(
        persistence: MemoryChoirPersistence(),
        mediaRoot: () async => tmp,
      );
      await store.load();
    });
    tearDown(() => tmp.delete(recursive: true));

    test('a step reached before the work was made counts after', () async {
      store.assignments.addAll([
        _task('a1', [_piece('p1', 'Gloria', from: 5, to: 8)]),
        _task('a2', [
          _piece('q1', 'Gloria', from: 5, to: 8),
          _piece('q2', 'Gloria', from: 9, to: 12),
        ], day: 2),
      ]);
      await store.reachStep('a1', 'p1', PartStep.carry);
      expect(store.ladderStep('a2', 'q1'), isNull);
      for (final a in [...store.assignments]) {
        await store.replaceAssignment(
          a.withPieces([for (final p in a.pieces) p.withWork('w1')]),
        );
      }
      expect(store.ladderStep('a1', 'p1'), PartStep.carry);
      expect(store.ladderStep('a2', 'q1'), PartStep.carry);
      expect(store.ladderStep('a2', 'q2'), isNull, reason: 'other bars');

      // Once the old assignment is gone, what was reached since stays.
      await store.reachStep('a2', 'q1', PartStep.alone);
      store.assignments
        ..clear()
        ..add(
          _task('a3', [_piece('r1', 'Gloria', from: 5, to: 8, work: 'w1')]),
        );
      expect(store.ladderStep('a3', 'r1'), PartStep.alone);
    });
  });

  group('a choir on the device', () {
    late Directory tmp;
    late ChoirStore sef, ece;
    late Choir choir;
    Future<ChoirStore> phone(
      String name, [
      MemoryChoirPersistence? disk,
    ]) async {
      final root = await Directory('${tmp.path}/$name').create();
      final s = ChoirStore(
        persistence: disk ?? MemoryChoirPersistence(),
        mediaRoot: () async => root,
      );
      await s.load();
      return s;
    }

    ChoirBundles bundles(ChoirStore s) => ChoirBundles(s, () async => tmp);

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('works');
      sef = await phone('sef');
      ece = await phone('ece');
      choir = await sef.createChoir('Koro', 'Şef');
    });
    tearDown(() => tmp.delete(recursive: true));

    Future<String> addMidi(String name) async {
      final f = File('${tmp.path}/$name')..writeAsBytesSync(fourBarSatb());
      return (await sef.addMidi(
        choir: choir,
        sourcePath: f.path,
        fileName: name,
        rights: RightsDeclaration.publicDomain,
        trackParts: const {},
      )).id;
    }

    test('works reach the singers with the package, files included', () async {
      final midi = await addMidi('gloria.mid');
      final w = await sef.workRepo.create(
        choirId: choir.id,
        title: 'Gloria',
        composer: 'Vivaldi',
        midiIds: [midi],
      );
      final path = await bundles(sef).exportChoir(choir);
      final opened = await bundles(ece).open(path);
      await bundles(
        ece,
      ).join(opened.preview!, displayName: 'Ece', part: ChoirPart.soprano);
      final got = ece.workRepo.of(choir.id).single;
      expect(got.toJson(), w.toJson());
      expect(ece.workRepo.midiOf(got).single.id, midi);
      expect(File(await ece.mediaPath(midi)).existsSync(), isTrue);

      // The next package replaces the list.
      await sef.workRepo.update(got, (w) => w.revised(title: 'Gloria RV 589'));
      await bundles(ece).open(await bundles(sef).exportChoir(choir));
      expect(ece.workRepo.of(choir.id).single.title, 'Gloria RV 589');
      expect(ece.workRepo.of(choir.id).single.folder, 'Gloria');
    });

    test('works survive a restart and go with the choir', () async {
      final disk = MemoryChoirPersistence();
      final s = await phone('disk', disk);
      final c = await s.createChoir('Koro', 'Şef');
      final w = await s.workRepo.create(choirId: c.id, title: 'Gloria');
      await s.replaceAssignment(
        Assignment(
          id: 'a1',
          choirId: c.id,
          title: 'Ödev',
          parts: ChoirPart.values,
          pieces: [_piece('p1', 'Gloria', work: w.id)],
          createdAt: DateTime.utc(2026, 12),
        ),
      );
      await s.reachStep('a1', 'p1', PartStep.lead);
      final again = await phone('disk', disk);
      expect(again.workRepo.of(c.id).single.toJson(), w.toJson());
      expect(again.ladderStep('a1', 'p1'), PartStep.lead);
      expect(again.workRepo.canRemove(w), isFalse);
      await again.forgetChoir(again.choir(c.id)!);
      expect(again.works, isEmpty);
      expect(again.ladder, isEmpty);
    });

    test('only the conductor changes works', () async {
      final opened = await bundles(
        ece,
      ).open(await bundles(sef).exportChoir(choir));
      await bundles(
        ece,
      ).join(opened.preview!, displayName: 'Ece', part: ChoirPart.soprano);
      expect(
        () => ece.workRepo.create(choirId: choir.id, title: 'Gloria'),
        throwsStateError,
      );
    });
  });

  group('an online choir', () {
    late ChoirLab lab;
    setUp(() async => lab = await ChoirLab.open());
    tearDown(() => lab.close());

    test('linking keeps ids, takes and marks, and can be run again', () async {
      final sef = await lab.phone('sef');
      final a = lab.assignment();
      await sef.publish(a);
      final ece = await lab.phone('ece');
      await ece.reachStep(a.id, 'p1', PartStep.alone);
      await ece.setReady(a, 'p1', ready: true);
      await ece.markSent(await lab.draft(ece, a));

      lab.work.migrated = true;
      await sef.syncOnline(lab.choirId);
      final groups = sef.workRepo.suggestions(lab.choirId);
      expect([for (final g in groups) g.title], ['Gloria', 'Kyrie']);
      await sef.workRepo.link(lab.choirId, [
        groups.first.withDetails(
          title: 'Gloria RV 589',
          composer: 'Vivaldi',
          voicing: 'SATB',
        ),
      ]);
      final w = sef.workRepo.of(lab.choirId).single;
      expect(w.title, 'Gloria RV 589');
      expect(w.folder, 'Gloria', reason: 'its files are already there');
      expect(sef.workRepo.suggestions(lab.choirId).single.title, 'Kyrie');
      await sef.workRepo.link(lab.choirId, []);
      expect(sef.workRepo.of(lab.choirId), hasLength(1));

      await ece.syncOnline(lab.choirId);
      final piece = ece.assignments.single.piece('p1')!;
      expect(piece.workId, w.id);
      expect(piece.title, 'Gloria');
      expect(ece.isReady(a.id, 'p1'), isTrue);
      expect(ece.submissions.single.pieceId, 'p1');
    });

    test(
      'a linking cut short is finished by the next try, as one work',
      () async {
        lab.work.migrated = true;
        final sef = await lab.phone('sef');
        for (final id in ['a1', 'a2']) {
          await sef.publish(
            lab.assignment(id: id, pieces: [_piece('p1', 'Gloria')]),
          );
        }
        final groups = sef.workRepo.suggestions(lab.choirId);
        expect(groups.single.pieces, hasLength(2));
        // The second assignment is refused: its file is gone for a moment.
        final remote = lab.remotes['sef']!;
        remote.failAssignmentAfter = 1;
        await expectLater(
          sef.workRepo.link(lab.choirId, groups),
          throwsA(anything),
        );
        expect([
          for (final a in lab.work.assignments)
            if (a.pieces.single.workId != null) a.id,
        ], hasLength(1));
        remote.failAssignmentAfter = null;
        await sef.workRepo.link(lab.choirId, groups);
        final w = lab.work.works.single;
        expect(
          [for (final a in lab.work.assignments) a.pieces.single.workId],
          [w.id, w.id],
        );
      },
    );

    test('a second assignment uses the work with no upload and keeps the '
        'step', () async {
      lab.work.migrated = true;
      final sef = await lab.phone('sef');
      final f = File('${lab.tmp.path}/gloria.mid')
        ..writeAsBytesSync(fourBarSatb());
      final midi = await sef.addMidi(
        choir: sef.choir(lab.choirId)!,
        sourcePath: f.path,
        fileName: 'gloria.mid',
        rights: RightsDeclaration.publicDomain,
        trackParts: const {1: ChoirPart.soprano},
        work: 'Gloria',
      );
      final w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
        midiIds: [midi.id],
      );
      AssignmentPiece passage(String id) => _piece(
        id,
        'Gloria',
        from: 2,
        to: 3,
        work: w.id,
        midi: sef.workRepo.midiOf(w).single.id,
      );
      await sef.publish(lab.assignment(id: 'a1', pieces: [passage('p1')]));
      final ece = await lab.phone('ece');
      await ece.reachStep('a1', 'p1', PartStep.together);
      final uploads = lab.remotes['sef']!.uploads.length;
      await sef.publish(lab.assignment(id: 'a2', pieces: [passage('p9')]));
      expect(lab.remotes['sef']!.uploads.length, uploads);
      await ece.syncOnline(lab.choirId);
      expect(ece.ladderStep('a2', 'p9'), PartStep.together);
      expect(ece.isReady('a2', 'p9'), isFalse, reason: 'a word per homework');
    });

    test('takes go to the folder of the work, whatever it is called', () async {
      lab.work.migrated = true;
      final sef = await lab.phone('sef');
      final w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
      );
      await sef.workRepo.update(w, (w) => w.revised(title: 'Yeni ad'));
      final a = lab.assignment(pieces: [_piece('p1', 'Yeni ad', work: w.id)]);
      await sef.publish(a);
      final ece = await lab.phone('ece');
      await ece.markSent(await lab.draft(ece, a));
      expect(lab.remotes['ece']!.uploads.last.$2, 'Gloria');
    });

    test('what two phones save does not undo each other', () async {
      lab.work.migrated = true;
      final phone = await lab.phone('sef');
      final w = await phone.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
      );
      final tablet = await lab.phone('sef');
      await tablet.workRepo.update(w, (w) => w.revised(composer: 'Vivaldi'));
      await phone.workRepo.update(w, (w) => w.revised(title: 'Gloria 2'));
      expect(lab.work.works.single.composer, 'Vivaldi');
      expect(lab.work.works.single.title, 'Gloria 2');
    });

    test('a work in use stays; one without assignments can go', () async {
      lab.work.migrated = true;
      final sef = await lab.phone('sef');
      final w = await sef.workRepo.create(
        choirId: lab.choirId,
        title: 'Gloria',
      );
      final a = lab.assignment(pieces: [_piece('p1', 'Gloria', work: w.id)]);
      await sef.publish(a);
      await expectLater(
        sef.workRepo.remove(w),
        throwsA(
          isA<ChoirBackendException>().having(
            (e) => e.problem,
            'problem',
            BackendProblem.outOfDate,
          ),
        ),
      );
      await sef.deleteAssignment(a);
      await sef.workRepo.remove(w);
      expect(lab.work.works, isEmpty);
    });

    test('a closed assignment refuses a take; the draft stays', () async {
      lab.work.migrated = true;
      final sef = await lab.phone('sef');
      final a = lab.assignment();
      await sef.publish(a);
      final ece = await lab.phone('ece');
      final draft = await lab.draft(ece, a);
      await sef.setAssignmentClosed(a, closed: true);
      await expectLater(
        ece.markSent(draft),
        throwsA(
          isA<ChoirBackendException>().having(
            (e) => e.problem,
            'problem',
            BackendProblem.assignmentClosed,
          ),
        ),
      );
      final kept = ece.mySubmission(a.id, 'p1')!;
      expect(File(await ece.mediaPath(kept.recordingId!)).existsSync(), isTrue);
    });

    test('a server without works offers none and still syncs', () async {
      final sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
      expect(sef.workRepo.supported(lab.choirId), isFalse);
      expect(
        () => sef.workRepo.create(choirId: lab.choirId, title: 'Gloria'),
        throwsStateError,
      );
      lab.work.migrated = true;
      lab.pass(const Duration(minutes: 2));
      await sef.sync.refresh(lab.choirId);
      expect(sef.workRepo.supported(lab.choirId), isTrue);
    });

    test('nothing is read while the counter stands still', () async {
      lab.work.migrated = true;
      final ece = await lab.phone('ece');
      final remote = lab.remotes['ece']!;
      final pulls = remote.pulls;
      lab.pass(const Duration(minutes: 2));
      await ece.sync.refresh(lab.choirId);
      expect(remote.versionAsks, 1);
      expect(remote.pulls, pulls);
      expect(ece.sync.lastAt(lab.choirId), lab.server.now);

      final sef = await lab.phone('sef');
      await sef.publish(lab.assignment());
      lab.pass(const Duration(minutes: 2));
      await ece.sync.refresh(lab.choirId);
      expect(remote.pulls, pulls + 1);
      expect(ece.assignments, hasLength(1));

      // Asked for by hand it is read in full.
      await ece.sync.refresh(lab.choirId, force: true);
      expect(remote.pulls, pulls + 2);
    });
  });
}
