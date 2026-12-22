import 'dart:io';

import 'package:resonia/choir/data/choir_store.dart';
import 'package:resonia/choir/domain/assignment.dart';
import 'package:resonia/choir/domain/choir.dart';
import 'package:resonia/choir/domain/submission.dart';

import 'fake_choir_backend.dart';
import 'fake_choir_remote.dart';

/// An online choir with a conductor and singers, each on their own phone,
/// and one clock for all of them.
class ChoirLab {
  ChoirLab._(this.tmp, this.server, this.work, this.choirId);

  final Directory tmp;
  final FakeChoirServer server;
  final FakeWorkServer work;
  final String choirId;
  final remotes = <String, FakeChoirRemote>{};
  final roots = <String, MemoryChoirPersistence>{};

  static Future<ChoirLab> open() async {
    final tmp = await Directory.systemTemp.createTemp('choir_lab');
    final server = FakeChoirServer();
    final work = FakeWorkServer(
      server,
      await Directory('${tmp.path}/drive').create(),
    );
    final sef = FakeChoirBackend(server, signedInAs: 'sef');
    final id = await sef.createChoir('Koro', 'Şef');
    final code = await sef.createInvite(id);
    for (final (who, part) in [
      ('ece', ChoirPart.soprano),
      ('aylin', ChoirPart.alto),
    ]) {
      final b = FakeChoirBackend(server, signedInAs: who);
      await sef.decideJoin(await b.requestJoin(code, who, part), approve: true);
    }
    server.drives[id] = 'koro@gmail.com';
    return ChoirLab._(tmp, server, work, id);
  }

  Future<void> close() => tmp.delete(recursive: true);

  Future<ChoirStore> phone(String user, {bool synced = true}) async {
    final root = await Directory('${tmp.path}/$user').create();
    final store = ChoirStore(
      persistence: roots[user] ??= MemoryChoirPersistence(),
      mediaRoot: () async => root,
      clock: () => server.now,
    );
    store.remote = remotes[user] = FakeChoirRemote(
      work,
      FakeChoirBackend(server, signedInAs: user),
    );
    await store.load();
    await store.setConsent();
    if (synced) await store.syncOnline(choirId);
    return store;
  }

  void pass(Duration time) => server.now = server.now.add(time);

  Assignment assignment({
    String id = 'a1',
    String title = 'Gloria',
    List<ChoirPart> parts = const [ChoirPart.soprano, ChoirPart.alto],
    List<AssignmentPiece>? pieces,
    DateTime? dueAt,
  }) => Assignment(
    id: id,
    choirId: choirId,
    title: title,
    parts: parts,
    pieces:
        pieces ??
        [
          AssignmentPiece(id: 'p1', title: 'Gloria', mode: PieceMode.lyrics),
          AssignmentPiece(id: 'p2', title: 'Kyrie', mode: PieceMode.solfege),
        ],
    createdAt: server.now,
    dueAt: dueAt,
  );

  Future<Submission> draft(
    ChoirStore store,
    Assignment a, {
    String piece = 'p1',
  }) async {
    final src = File('${tmp.path}/take.wav')..writeAsBytesSync([1, 2, 3]);
    return store.keepTake(
      assignment: a,
      piece: a.piece(piece)!,
      sourcePath: src.path,
      fileName: 'take.wav',
      durationMs: 30000,
      kind: TakeKind.unaccompanied,
    );
  }
}
