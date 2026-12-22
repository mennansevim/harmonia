// KORO-REF-01 F0: what a conductor may change once an assignment is out.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/assignment_edit.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/submission.dart';

import 'support/choir_lab.dart';

Matcher refused(AssignmentEditProblem p) => throwsA(
  isA<AssignmentEditRefused>().having((e) => e.problems, 'problems', [p]),
);

void main() {
  late ChoirLab lab;
  late ChoirStore sef, ece;
  late Assignment a;

  setUp(() async {
    lab = await ChoirLab.open();
    sef = await lab.phone('sef');
    a = lab.assignment(dueAt: lab.server.now.add(const Duration(days: 7)));
    await sef.publish(a);
    ece = await lab.phone('ece');
  });
  tearDown(() => lab.close());

  /// The soprano ece sends a take of p1; the conductor has not looked.
  Future<void> send() async => ece.markSent(await lab.draft(ece, a));

  Assignment edit({
    String? title,
    List<ChoirPart>? parts,
    List<AssignmentPiece>? pieces,
    String note = '',
    DateTime? dueAt,
  }) => a.revised(
    title: title ?? a.title,
    parts: parts ?? a.parts,
    pieces: pieces ?? a.pieces,
    note: note,
    dueAt: dueAt,
  );

  AssignmentPiece p1({
    String title = 'Gloria',
    PieceMode mode = PieceMode.lyrics,
    int? from,
    int? to,
    String section = '',
    String voicing = 'SATB',
  }) => AssignmentPiece(
    id: 'p1',
    title: title,
    mode: mode,
    fromMeasure: from,
    toMeasure: to,
    sectionNote: section,
    voicing: voicing,
  );

  test('before any take everything can change', () async {
    await sef.updateAssignment(
      edit(
        title: 'Yeni',
        parts: const [ChoirPart.alto],
        pieces: [p1(from: 3, to: 9)],
      ),
    );
    await ece.syncOnline(lab.choirId);
    final now = ece.assignments.single;
    expect(now.title, 'Yeni');
    expect(now.parts, [ChoirPart.alto]);
    expect(now.pieces.single.toMeasure, 9);
    expect(now.dueAt, isNull);
    expect(now.createdAt, a.createdAt);
  });

  group('after a take', () {
    setUp(send);

    for (final (name, change, problem)
        in <(String, Assignment Function(), AssignmentEditProblem?)>[
          (
            'title, note and date',
            () => edit(title: 'Yeni', note: 'Not'),
            null,
          ),
          (
            'the title and voicing of the sung piece',
            () => edit(
              pieces: [
                p1(title: 'G', voicing: 'SSA'),
                a.pieces[1],
              ],
            ),
            null,
          ),
          (
            'a piece added',
            () => edit(
              pieces: [
                ...a.pieces,
                AssignmentPiece(
                  id: 'p3',
                  title: 'Credo',
                  mode: PieceMode.lyrics,
                ),
              ],
            ),
            null,
          ),
          (
            'a part added',
            () => edit(parts: [...a.parts, ChoirPart.tenor]),
            null,
          ),
          ('a piece without takes removed', () => edit(pieces: [p1()]), null),
          (
            'a part without takes removed',
            () => edit(parts: const [ChoirPart.soprano]),
            null,
          ),
          (
            'other measures',
            () => edit(pieces: [p1(from: 1, to: 4), a.pieces[1]]),
            AssignmentEditProblem.passage,
          ),
          (
            'another way of singing',
            () => edit(
              pieces: [
                p1(mode: PieceMode.solfege),
                a.pieces[1],
              ],
            ),
            AssignmentEditProblem.passage,
          ),
          (
            'another section',
            () => edit(
              pieces: [
                p1(section: 'Nakarat'),
                a.pieces[1],
              ],
            ),
            AssignmentEditProblem.passage,
          ),
          (
            'the sung piece removed',
            () => edit(pieces: [a.pieces[1]]),
            AssignmentEditProblem.removed,
          ),
          (
            'the part that sent removed',
            () => edit(parts: const [ChoirPart.alto]),
            AssignmentEditProblem.removed,
          ),
          (
            'a shorter limit',
            () => Assignment(
              id: a.id,
              choirId: a.choirId,
              title: a.title,
              parts: a.parts,
              pieces: a.pieces,
              createdAt: a.createdAt,
              maxRecordingSeconds: a.maxRecordingSeconds - 1,
            ),
            AssignmentEditProblem.shorter,
          ),
        ]) {
      test('$name: ${problem?.name ?? 'allowed'}', () async {
        // The conductor's phone has not seen the take: the rule reads first.
        expect(sef.submissionsOf(a.id), isEmpty);
        if (problem == null) {
          await sef.updateAssignment(change());
          await ece.syncOnline(lab.choirId);
          expect(ece.submissionsOf(a.id), hasLength(1));
        } else {
          await expectLater(sef.updateAssignment(change()), refused(problem));
          expect(lab.work.assignments.single.toJson(), a.toJson());
        }
      });
    }

    test('it cannot be deleted, only closed', () async {
      await expectLater(
        sef.deleteAssignment(a),
        refused(AssignmentEditProblem.hasTakes),
      );
      expect(lab.work.assignments, hasLength(1));
      await sef.setAssignmentClosed(a, closed: true);
      // The take is still there to answer.
      expect(sef.reviewQueue(lab.choirId), hasLength(1));
    });
  });

  test('an unsent take does not lock the assignment', () async {
    await lab.draft(ece, a);
    await sef.updateAssignment(edit(pieces: [a.pieces[1]]));
    await ece.syncOnline(lab.choirId);
    // It is kept for the singer, apart from the work they can still send.
    final stray = ece.strayDrafts(lab.choirId).single;
    final file = File(await ece.mediaPath(stray.recordingId!));
    expect(file.existsSync(), isTrue);
    await ece.removeDraft(stray);
    expect(ece.strayDrafts(lab.choirId), isEmpty);
    expect(file.existsSync(), isFalse);
  });

  test('a draft of a part taken out is not lost from view', () async {
    final draft = await lab.draft(ece, a);
    expect(ece.strayDrafts(lab.choirId), isEmpty);
    await sef.updateAssignment(edit(parts: const [ChoirPart.alto]));
    await ece.syncOnline(lab.choirId);
    expect(ece.strayDrafts(lab.choirId).single.id, draft.id);
  });

  test('past its due date it still closes, reopens and is edited', () async {
    lab.pass(const Duration(days: 30));
    await sef.setAssignmentClosed(a, closed: true);
    expect(lab.work.assignments.single.isClosed, isTrue);
    await sef.setAssignmentClosed(a, closed: false);
    await sef.updateAssignment(edit(note: 'Geç de olur', dueAt: a.dueAt));
    expect(lab.work.assignments.single.note, 'Geç de olur');
    expect(lab.work.assignments.single.dueAt, a.dueAt);
  });

  test('one whose MIDI is gone can still be closed', () async {
    final b = lab.assignment(
      id: 'b1',
      pieces: [
        AssignmentPiece(
          id: 'p1',
          title: 'X',
          mode: PieceMode.lyrics,
          midiReferenceId: '${'a' * 16}.mid',
        ),
      ],
    );
    final store = ChoirStore(
      persistence: MemoryChoirPersistence(),
      mediaRoot: () async => lab.tmp,
      clock: () => lab.server.now,
    );
    await store.load();
    store.choirs.add(
      Choir(
        id: lab.choirId,
        name: 'Cihaz',
        conductorId: store.myId,
        createdAt: lab.server.now,
      ),
    );
    store.assignments.add(b);
    await store.setAssignmentClosed(b, closed: true);
    expect(store.assignments.single.isClosed, isTrue);
  });

  test('deleting removes it for everyone with its ready marks', () async {
    final draft = await lab.draft(ece, a);
    await sef.deleteAssignment(a);
    expect(sef.assignments, isEmpty);
    await ece.syncOnline(lab.choirId);
    expect(ece.assignments, isEmpty);
    expect(ece.strayDrafts(lab.choirId).single.id, draft.id);
  });

  test('changing one deleted elsewhere says it is gone', () async {
    final other = await lab.phone('sef');
    await other.deleteAssignment(a);
    await expectLater(
      sef.updateAssignment(edit(title: 'Yeni')),
      refused(AssignmentEditProblem.gone),
    );
    expect(lab.work.assignments, isEmpty);
  });

  test('a singer cannot change, close or delete', () async {
    await expectLater(ece.updateAssignment(edit()), throwsStateError);
    await expectLater(
      ece.setAssignmentClosed(a, closed: true),
      throwsStateError,
    );
    await expectLater(ece.deleteAssignment(a), throwsStateError);
  });

  test(
    'a closed assignment is not due; opening again brings it back',
    () async {
      expect(ece.nextDue()?.$2.id, a.id);
      await sef.setAssignmentClosed(a, closed: true);
      await ece.syncOnline(lab.choirId);
      expect(ece.assignments.single.isClosed, isTrue);
      expect(ece.nextDue(), isNull);
      await sef.setAssignmentClosed(a, closed: false);
      await ece.syncOnline(lab.choirId);
      expect(ece.nextDue()?.$2.id, a.id);
    },
  );

  test('a device choir closes but does not delete', () async {
    final store = ChoirStore(
      persistence: MemoryChoirPersistence(),
      mediaRoot: () async => lab.tmp,
      clock: () => lab.server.now,
    );
    await store.load();
    store.choirs.add(
      Choir(
        id: lab.choirId,
        name: 'Cihaz',
        conductorId: store.myId,
        createdAt: lab.server.now,
      ),
    );
    await store.publish(a);
    expect(store.canDeleteAssignment(a), isFalse);
    await store.setAssignmentClosed(a, closed: true);
    expect(store.assignments.single.isClosed, isTrue);
  });

  test('closedAt is written only when set and read when missing', () {
    expect(a.toJson().containsKey('closedAt'), isFalse);
    expect(Assignment.fromJson(a.toJson()).isClosed, isFalse);
    final closed = a.withClosedAt(lab.server.now);
    expect(Assignment.fromJson(closed.toJson()).closedAt, lab.server.now);
    expect(
      closed
          .revised(
            title: 'x',
            parts: a.parts,
            pieces: a.pieces,
            note: '',
            dueAt: null,
          )
          .isClosed,
      isTrue,
    );
  });

  test(
    'uploaded MIDI is offered again, newest first, only if allowed',
    () async {
      Future<ReferenceAsset> add(String name, RightsDeclaration rights) async {
        lab.pass(const Duration(minutes: 1));
        final src = File('${lab.tmp.path}/$name')
          ..writeAsBytesSync(name.codeUnits);
        return sef.addMidi(
          choir: sef.choir(lab.choirId)!,
          sourcePath: src.path,
          fileName: name,
          rights: rights,
          trackParts: const {1: ChoirPart.soprano},
        );
      }

      final old = await add('eski.mid', RightsDeclaration.ownRecording);
      final fresh = await add('yeni.mid', RightsDeclaration.publicDomain);
      expect(sef.midiOf(lab.choirId).map((r) => r.id), [fresh.id, old.id]);
      expect(sef.midiOf('baska'), isEmpty);
      await sef.updateAssignment(
        edit(
          pieces: [
            a.pieces[0],
            AssignmentPiece(
              id: 'p9',
              title: 'Sanctus',
              mode: PieceMode.lyrics,
              midiReferenceId: old.id,
            ),
          ],
        ),
      );
      expect(sef.worksOf(old), {'Sanctus'});
      expect(sef.worksOf(fresh), isEmpty);
    },
  );

  test('sent means not a draft', () async {
    await lab.draft(ece, a);
    expect(ece.submissions.single.status, SubmissionStatus.draft);
    expect(ece.submissionsOf(a.id), isEmpty);
  });
}
